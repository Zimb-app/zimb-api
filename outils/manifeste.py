"""Manifeste et journal des changements de l'API zimb v1 (version de référence, copiée dans chaque projet).

À appeler après avoir construit le catalogue, à la place de l'écriture directe de catalogue.json :

    import manifeste
    manifeste.publier(dossier_api_v1, "play", catalogue, site="https://play.zimb.app", volatils=("details.installations_n",))

Fichiers écrits dans api/v1/ :
  catalogue.json      le catalogue complet, avec son numéro de « revision »
  manifeste.json      petit fichier lu par l'application à chaque synchronisation
  empreintes.json     {id: empreinte} de chaque élément (contrôle et réconciliation)
  journal/<n>.json    les changements de la révision n-1 à n : ajouts, modifs (éléments complets), suppressions (id)

Une révision n'est créée que si au moins un élément a changé : relancer sans changement ne touche à rien.
Les champs « volatils » (popularité, nombre de votes…) ne comptent pas dans l'empreinte : leur variation seule
ne crée pas de révision ; leur valeur est mise à jour la prochaine fois que l'élément change pour une autre raison.
"""
import hashlib, json, os
from datetime import datetime, timedelta, timezone

GARDER_JOURS = 30        # journaux conservés
GARDER_MAXI = 400        # et au plus ce nombre de révisions


def _lire(chemin, defaut=None):
    try:
        with open(chemin, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError):
        return defaut


def _ecrire(chemin, obj):
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    tmp = chemin + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(obj, f, ensure_ascii=False, separators=(",", ":"))
    os.replace(tmp, chemin)
    return os.path.getsize(chemin)


def _sans(element, volatils):
    """Copie de l'élément sans les champs volatils (chemins pointés : « details.popularite »)."""
    e = json.loads(json.dumps(element))
    for chemin in volatils:
        o, parts = e, chemin.split(".")
        for p in parts[:-1]:
            o = o.get(p) if isinstance(o, dict) else None
            if o is None:
                break
        if isinstance(o, dict):
            o.pop(parts[-1], None)
    return e


def empreinte(element, volatils=()):
    brut = json.dumps(_sans(element, volatils), ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha1(brut.encode("utf-8")).hexdigest()[:12]


def publier(dossier, projet, catalogue, site, volatils=()):
    """Écrit catalogue, manifeste, empreintes et, s'il y a du changement, une nouvelle entrée de journal.
    Retourne (revision, nb_ajouts, nb_modifs, nb_suppressions)."""
    maintenant = datetime.now(timezone.utc)
    ancien = _lire(os.path.join(dossier, "manifeste.json"), {}) or {}
    anciennes = _lire(os.path.join(dossier, "empreintes.json"), {}) or {}
    anciennes = anciennes.get("empreintes", anciennes) if isinstance(anciennes, dict) else {}
    revision = int(ancien.get("revision") or 0)

    elements = catalogue.get("elements", [])
    par_id = {}
    for e in elements:  # un id en double garderait la dernière version : on garde la première, comme l'affichage
        par_id.setdefault(e["id"], e)
    nouvelles = {i: empreinte(e, volatils) for i, e in par_id.items()}

    ajouts = [par_id[i] for i in nouvelles if i not in anciennes]
    modifs = [par_id[i] for i in nouvelles if i in anciennes and anciennes[i] != nouvelles[i]]
    suppressions = [i for i in anciennes if i not in nouvelles]
    change = bool(ajouts or modifs or suppressions) or not ancien

    journal = list(ancien.get("journal") or [])
    if change:
        revision += 1
        if ancien:  # la toute première révision n'a pas de journal : l'application charge le catalogue complet
            entree = {"version": 1, "projet": projet, "revision": revision, "precedente": revision - 1,
                      "maj": maintenant.isoformat(timespec="seconds"),
                      "ajouts": ajouts, "modifs": modifs, "suppressions": suppressions}
            octets = _ecrire(os.path.join(dossier, "journal", f"{revision}.json"), entree)
            journal.insert(0, {"revision": revision, "maj": entree["maj"], "ajouts": len(ajouts), "modifs": len(modifs),
                               "suppressions": len(suppressions), "octets": octets,
                               "url": f"{site}/api/v1/journal/{revision}.json"})
        # ménage : au-delà de 30 jours (ou de 400 révisions), les journaux disparaissent ;
        # une application plus en retard recharge simplement le catalogue complet
        limite = (maintenant - timedelta(days=GARDER_JOURS)).isoformat()
        journal = [j for j in journal if j["maj"] >= limite][:GARDER_MAXI]
        dossier_journal = os.path.join(dossier, "journal")
        if os.path.isdir(dossier_journal):
            gardes = {f"{j['revision']}.json" for j in journal}
            for n in os.listdir(dossier_journal):
                if n.endswith(".json") and n not in gardes:
                    os.remove(os.path.join(dossier_journal, n))

    f_catalogue = os.path.join(dossier, "catalogue.json")
    if change or not os.path.exists(f_catalogue):
        _ecrire(f_catalogue, dict(catalogue, revision=revision))
    if change:
        _ecrire(os.path.join(dossier, "empreintes.json"), {"version": 1, "projet": projet, "revision": revision, "empreintes": nouvelles})
        _ecrire(os.path.join(dossier, "manifeste.json"), {
            "version": 1,
            "projet": projet,
            "revision": revision,
            "maj": maintenant.isoformat(timespec="seconds"),
            "total": len(par_id),
            "catalogue": {"url": f"{site}/api/v1/catalogue.json", "octets": os.path.getsize(f_catalogue)},
            "empreintes": f"{site}/api/v1/empreintes.json",
            # une application à la révision r peut se mettre à jour par le journal si r >= rattrapable_depuis
            "rattrapable_depuis": (journal[-1]["revision"] - 1) if journal else revision,
            "journal": journal,
            "volatils": list(volatils),
        })
    return revision, len(ajouts), len(modifs), len(suppressions)
