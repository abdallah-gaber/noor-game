"""Prepare the local SPEC-007 presentation review and candidate queue."""

from hashlib import sha256
import json

from curriculum_review_patch import load_review_handoff
from generate_curriculum_review import OUTPUT, ROOT, source_key, text


CANDIDATES = {
    "I01": "Recheck the applied K1 source correction and its linked variant wording.",
    "I02": "Check each citation against its specific claim and review any proposed visual cues.",
    "W03": "Recheck the applied Q10 citation correction and its coverage of the linked knowledge records.",
    "W07": "Check the source support for each example and the scope of any scored scenario.",
    "W10": "Check the scope of preparation examples and retain the prayer-readiness boundary.",
    "S01": "Resolve the retained historical edition review before approving dependent claims.",
    "S10": "Review the cited historical sequence and any proposed geographical claims.",
    "P01": "Verify historical locators and claim alignment before adapting choices or scenarios.",
    "P12": "Resolve the open cited-attribution gate and review affected classifications.",
}

PRESENTATION = {
    "W05-VIS-01": "Discovery medallions and effects. Check the face and forearm splash, the head wipe and the foot splash against K1–K3 and E01. Check that the illustrative marks demonstrate the distinction without implying a required gesture, pattern or order.",
    "W05-VIS-02": "Arm and foot boundary labels and gold markers. Check their position on both reliefs against K2, K3, Q04 and Q10, including whether a single representative limb and the simplified anatomy could mislead.",
    "W05-INT-01": "Guided placement and feedback. Review the tool icons and Arabic cues, wrong-tool feedback, the verbatim K1–K3 reveals and the transition after all four objects. Check that the free exploration order is understood as a game mechanic.",
    "W05-INT-02": "Independent and assisted sorting presentation. Review the head relief versus the grouped face, arms and feet; the wash/wipe tools; tap and drag equivalence; the E01 wording and answer display; and the assistance cues after two retries. The underlying E01 definition is reused exactly.",
}

FILES = (
    "lib/adventure/adventure_routes.dart",
    "lib/adventure/w05_content.dart",
    "lib/adventure/w05_mission.dart",
    "lib/adventure/w05_scene_art.dart",
    "lib/adventure/wudu_discovery_art.dart",
    "lib/adventure/wudu_courtyard.dart",
    "lib/adventure/wudu_courtyard_frame.dart",
    "lib/adventure/worship_adventure_map.dart",
    "lib/adventure/worship_map_art.dart",
    "lib/home/noor_lantern.dart",
    "lib/challenges/game_session.dart",
)


def fingerprint(path):
    return sha256(path.read_bytes()).hexdigest()


def private_link(anchor, label=None):
    return f'<a href="../index.html#{text(anchor)}">{text(label or anchor)}</a>'


def candidate_queue(handoff, ledger):
    lessons = {
        lesson["id"]: (pack, lesson)
        for pack in handoff["corePacks"] for lesson in pack["lessons"]
    }
    trusted_ids = {record["recordId"] for record in ledger["approvals"]}
    source_review = {
        (row["scope"], row["sourceId"]): row
        for row in handoff["scientificReview"]["sourceLedger"]
    }
    rows = []
    for lesson_id, focus in CANDIDATES.items():
        pack, lesson = lessons[lesson_id]
        scope = pack["worldId"]
        knowledge = lesson["knowledgeUnits"]
        variants = [
            *lesson["challenges"],
            *(row for row in handoff["enhancement"]["additions"]
              if row["lessonId"] == lesson_id),
        ]
        ids = {lesson_id, *(row["id"] for row in (*knowledge, *variants))}
        if lesson["reviewStatus"] != "draft" or ids & trusted_ids:
            raise ValueError(f"Recheck changed approval state for {lesson_id}")
        sources = {source["id"]: source for source in pack["sources"]}
        refs = sorted({ref for row in (*knowledge, *variants) for ref in row["sourceRefs"]})
        checks = []
        for ref in refs:
            source = sources[ref]
            review = source_review.get((scope, ref), {})
            if not review.get("allLinkedClaimsVerified") or not review.get("finalApproval"):
                status = review.get("status", source.get("verificationStatus", source.get("status")))
                checks.append(f"{private_link(source_key(scope, ref), ref)} ({text(status)})")
        corrections = [
            f'{private_link(row["id"])} ({text(row["status"])})'
            for row in handoff["correctionQueue"]
            if ids.intersection((*row["ids"], *row.get("affectedVariantIds", [])))
        ]
        dependencies = ", ".join(private_link(row["id"]) for row in knowledge)
        rows.append(
            f'<li><h3>{private_link(lesson_id)}</h3><p>{text(focus)}</p>'
            f'<p>Source links to verify · {" · ".join(checks)}</p>'
            f'<p>Recorded corrections · {" · ".join(corrections) or "No linked correction entry; check the cited claims."}</p>'
            f'<p>Approval dependencies · Exact lesson, {dependencies}, the scoped source records, '
            f'and the selected variants from the {len(variants)} available draft variants. '
            'Review any new presentation separately.</p></li>'
        )
    return "".join(rows)


def main():
    handoff, _ = load_review_handoff()
    if not (OUTPUT / "index.html").is_file():
        raise SystemExit("Run python3 scripts/generate_curriculum_review.py first.")
    ledger = json.loads((ROOT / "assets/curriculum/approvals.json").read_text())
    bound = {"W05", "W05.K1", "W05.K2", "W05.K3", "W05.Q04", "W05.Q10", "W05.E01"}
    approvals = {
        row["recordId"]: row["digest"]
        for row in ledger["approvals"] if row["recordId"] in bound
    }
    if approvals.keys() != bound:
        raise ValueError("Missing one or more trusted W05 record digests")
    target = OUTPUT / "spec-007"
    target.mkdir(exist_ok=True)
    captures = {
        path.name: fingerprint(path)
        for path in sorted(target.glob("w05-*.png"))
    }
    manifest = {
        "status": "pendingOwnerApproval",
        "trustedFoundationDigests": approvals,
        "pendingItems": PRESENTATION,
        "implementationSha256": {name: fingerprint(ROOT / name) for name in FILES},
        "captureSha256": captures,
    }
    apk = ROOT / "build/playtest/noor-adventure-adult-review-0.2.0-build4.apk"
    if apk.is_file():
        manifest["adultReviewApkSha256"] = fingerprint(apk)
    request = target / "w05-presentation-request.json"
    request.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    items = "".join(f"<li><b>{text(key)}</b> {text(value)}</li>" for key, value in PRESENTATION.items())
    images = " · ".join(f'<a href="{text(name)}">{text(name)}</a>' for name in captures)
    queue = candidate_queue(handoff, ledger)
    (target / "index.html").write_text(f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Noor · Private SPEC-007 review</title>
<style>
body{{font:16px/1.55 system-ui,sans-serif;max-width:940px;margin:auto;padding:1.25rem;background:#faf5ea;color:#173431}}
section{{background:#fff;border:1px solid #d7c7a8;border-radius:12px;padding:1rem;margin-block:1rem}}
a{{color:#185a49}} li{{margin-block:.55rem}} h3{{margin-block:1rem .3rem}} code{{overflow-wrap:anywhere}}
</style>
<h1>Noor · Private discovery and sorting review</h1>
<p><a href="../index.html">Private curriculum review</a></p>
<section><h2>W05 presentation awaiting owner approval</h2>
<p>Review the exact prototype revision referenced below. The seven baseline records already have trusted approvals.
Record the owner decision for each of the four pending items against the request digest. Any changes require a new request.</p>
<p><a href="w05-presentation-request.json">Exact review request</a><br>
SHA-256 <code>{fingerprint(request)}</code></p>
<p>{images}</p><ol>{items}</ol></section>
<section><h2>Pending mission candidates</h2>
<p>The first five are the priority queue. This triage links existing evidence and corrections. Scientific review and final
exact-hash approval are pending for any selected records.</p>
<ol>{queue}</ol></section></html>
""", encoding="utf-8")
    print(f"Private SPEC-007 review: {target.relative_to(ROOT)}/index.html")


if __name__ == "__main__":
    main()
