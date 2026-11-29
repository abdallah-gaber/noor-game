"""Prepare the local SPEC-007 presentation review and candidate queue."""

from hashlib import sha256
import json
from subprocess import check_output

from curriculum_review_patch import json_bytes, load_review_handoff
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

W05_PRESENTATION = {
    "W05-VIS-01": "Discovery medallions and effects. Check the face and forearm splash, the head wipe and the foot splash against K1–K3 and E01. Check that the illustrative marks demonstrate the distinction without implying a required gesture, pattern or order.",
    "W05-VIS-02": "Arm and foot boundary labels and gold markers. Check their position on both reliefs against K2, K3, Q04 and Q10, including whether a single representative limb and the simplified anatomy could mislead.",
    "W05-INT-01": "Guided placement and feedback. Review the tool icons and Arabic cues, wrong-tool feedback, the verbatim K1–K3 reveals and the transition after all four objects. Check that the free exploration order is understood as a game mechanic.",
    "W05-INT-02": "Independent and assisted sorting presentation. Review the head relief versus the grouped face, arms and feet; the wash/wipe tools; tap and drag equivalence; the E01 wording and answer display; and the assistance cues after two retries. The underlying E01 definition is reused exactly.",
}

W05_FILES = (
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

S11_PRESENTATION = {
    "S11-VIS-01": "Review the fictional oasis, decorative trail, path tablet, open doorway and linked rings. Confirm that these read as teaching symbols and imply no historical location, route, artifact, depiction of people, or sequence.",
    "S11-NAR-01": "Review each object-to-fragment association against the verbatim K1–K3 text. Confirm that the Arabic cues and unrestricted order convey exploration without adding historical claims. K3 is discovery only.",
    "S11-INT-01": "Review the exact E01 prompt, matching pairs and explanation, their board presentation, drag and tap placement, retry language, and the illuminated assist after two missed submissions. Confirm the assessment covers K1 and K2.",
}

S11_FILES = (
    "lib/adventure/adventure_routes.dart",
    "lib/adventure/local_world_map.dart",
    "lib/adventure/local_world_art.dart",
    "lib/adventure/s11_content.dart",
    "lib/adventure/s11_journey.dart",
    "lib/adventure/s11_oasis_art.dart",
    "lib/adventure/world_explorer_art.dart",
    "lib/home/noor_lantern.dart",
    "lib/challenges/game_session.dart",
)

I03_PRESENTATION = {
    "I03-SCN-01": "Review the fictional garden, sleeve and heavy-book movement for the exact E01 scenario. The ordinary helper moves the book to the bench when asked. Check the caption and unchanged scene after a retry. No ritual or spiritual outcome is illustrated.",
    "I03-DEC-01": "Review the guided E01 and Q04 wording and transitions. Check that the Q04 devotional decision is text-only and has no implied physical or spiritual outcome.",
    "I03-ASM-01": "Review the exact Q03, Q06 and Q09 questions, answer labels, approved explanations, deferred retries and the visual/accessible assistance cue after two misses on the same question.",
}

P10_PRESENTATION = {
    "P10-SCN-01": "Review the explicitly fictional, contemporary library and the ordinary book-to-shelf animation. It illustrates a gentle response using an anonymous sleeve and book, with no depiction or reconstruction of the historical people or events.",
    "P10-DEC-01": "Review the guided Q10 kindness decision, exact explanation and retry cue. Confirm the fictional action supports the approved objective without adding a historical or religious claim.",
    "P10-ASM-01": "Review the exact Q01, Q04 and Q07 recognition questions, answers, explanations and accessible assisted-retry feedback. Check that image props carry no historical or answer association.",
}

DECISION_FILES = (
    "lib/adventure/adventure_routes.dart",
    "lib/adventure/local_world_map.dart",
    "lib/adventure/local_world_art.dart",
    "lib/adventure/decision_art.dart",
    "lib/adventure/decision_content.dart",
    "lib/adventure/decision_mission.dart",
    "lib/home/noor_lantern.dart",
    "lib/challenges/game_session.dart",
)

# Preserve the accepted engineering checkpoint's exact W05 evidence.
W05_COMMIT = "5d9159c39767ccd538d6fe9cb8911c72ede86be4"
S11_COMMIT = "606538436d61c971314b6e10a27800f5c4e37c1f"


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


def foundation_evidence(target, ledger, mission, bound):
    trusted = {row["recordId"]: row for row in ledger["approvals"]}
    catalog = {}
    for path in (ROOT / "assets/curriculum/packs").glob("starter.*.json"):
        pack = json.loads(path.read_text())
        catalog.update({record["id"]: (pack["packId"], record) for record in pack["records"]})
    sources = {ref for id in bound for ref in catalog[id][1].get("sourceRefs", [])}
    evidence = []
    for id in sorted(bound | sources):
        pack_id, record = catalog[id]
        approval = trusted[id]
        actual = sha256(json_bytes({"packId": pack_id, "record": record}, canonical=True)).hexdigest()
        if approval["packId"] != pack_id or approval["digest"] != actual:
            raise ValueError(f"Trusted record digest differs for {id}")
        evidence.append({"record": record, "approval": approval})
    output = target / f"{mission.lower()}-foundation.json"
    output.write_text(json.dumps(evidence, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return output


def presentation(target, ledger, mission, bound, items, paths, build, commit=None):
    approvals = {
        row["recordId"]: row["digest"]
        for row in ledger["approvals"] if row["recordId"] in bound
    }
    if approvals.keys() != bound:
        raise ValueError(f"Missing one or more trusted {mission} record digests")
    captures = {
        path.name: fingerprint(path)
        for path in sorted(target.glob(f"{mission.lower()}-*.png"))
    }
    implementation = {
        name: sha256(check_output(["git", "show", f"{commit}:{name}"], cwd=ROOT)).hexdigest()
        if commit else fingerprint(ROOT / name)
        for name in paths
    }
    manifest = {
        "status": "pendingOwnerApproval",
        "trustedFoundationDigests": approvals,
        "pendingItems": items,
        "implementationSha256": implementation,
        "captureSha256": captures,
    }
    apk = ROOT / f"build/playtest/noor-adventure-adult-review-0.2.0-build{build}.apk"
    if apk.is_file():
        manifest["adultReviewApkSha256"] = fingerprint(apk)
    foundation = foundation_evidence(target, ledger, mission, bound)
    if commit is None:
        manifest["foundationEvidenceSha256"] = fingerprint(foundation)
    request = target / f"{mission.lower()}-presentation-request.json"
    request.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    details = "".join(f"<li><b>{text(key)}</b> {text(value)} <strong>Pending</strong></li>" for key, value in items.items())
    images = " · ".join(f'<a href="{text(name)}">{text(name)}</a>' for name in captures)
    return f"""<section><h2>{mission} presentation awaiting owner approval</h2>
<p>For each item, record its ID and request digest with one decision: approve exact item, request changes, or defer. All items are pending.</p>
<p><a href="{request.name}">Exact review request</a> · <a href="{foundation.name}">Exact approved records and source locators</a><br>
SHA-256 <code>{fingerprint(request)}</code></p>
<p>{images}</p><ol>{details}</ol></section>"""


def main():
    handoff, _ = load_review_handoff()
    if not (OUTPUT / "index.html").is_file():
        raise SystemExit("Run python3 scripts/generate_curriculum_review.py first.")
    ledger = json.loads((ROOT / "assets/curriculum/approvals.json").read_text())
    target = OUTPUT / "spec-007"
    target.mkdir(exist_ok=True)
    w05 = presentation(
        target, ledger, "W05",
        {"W05", "W05.K1", "W05.K2", "W05.K3", "W05.Q04", "W05.Q10", "W05.E01"},
        W05_PRESENTATION, W05_FILES, 4, commit=W05_COMMIT,
    )
    s11 = presentation(
        target, ledger, "S11", {"S11", "S11.K1", "S11.K2", "S11.K3", "S11.E01"},
        S11_PRESENTATION, S11_FILES, 5, commit=S11_COMMIT,
    )
    i03 = presentation(
        target, ledger, "I03",
        {"I03", "I03.K1", "I03.K2", "I03.K3", "I03.E01", "I03.Q03", "I03.Q04", "I03.Q06", "I03.Q09"},
        I03_PRESENTATION, DECISION_FILES, 6,
    )
    p10 = presentation(
        target, ledger, "P10",
        {"P10", "P10.K1", "P10.K2", "P10.K3", "P10.Q01", "P10.Q04", "P10.Q07", "P10.Q10"},
        P10_PRESENTATION, DECISION_FILES, 6,
    )
    queue = candidate_queue(handoff, ledger)
    (target / "index.html").write_text(f"""<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Noor · Private SPEC-007 review</title>
<style>
body{{font:16px/1.55 system-ui,sans-serif;max-width:940px;margin:auto;padding:1.25rem;background:#faf5ea;color:#173431}}
section{{background:#fff;border:1px solid #d7c7a8;border-radius:12px;padding:1rem;margin-block:1rem}}
a{{color:#185a49}} li{{margin-block:.55rem}} h3{{margin-block:1rem .3rem}} code{{overflow-wrap:anywhere}}
</style>
<h1>Noor · Private SPEC-007 presentation review</h1>
<p><a href="../index.html">Private curriculum review</a></p>
<p>Consolidated owner review batch. W05 and S11 have engineering acceptance and remain pending for scientific approval.</p>
{w05}
{s11}
{i03}
{p10}
<section><h2>Pending mission candidates</h2>
<p>The first five are the priority queue. This triage links existing evidence and corrections. Scientific review and final
exact-hash approval are pending for any selected records.</p>
<ol>{queue}</ol></section></html>
""", encoding="utf-8")
    print(f"Private SPEC-007 review: {target.relative_to(ROOT)}/index.html")


if __name__ == "__main__":
    main()
