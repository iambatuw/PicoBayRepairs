"""Build a disposable, local Studio profile from the verified release place."""
from xml.etree import ElementTree as ET

from build import ROOT, verify

SEED = """
        -- Disposable showcase for local Studio only. This copy never reads live data.
        if RunService:IsStudio() and game.GameId == 0 then
            local demo = session.model.data
            demo.jobs, demo.serial, demo.cash, demo.xp = 8, 8, 5400, 865
            for i, fault in ipairs(Catalog.order) do
                demo.stamps[fault] = 1
                demo.records[Catalog.phone(i).device] = 1
            end
        end
"""


def showcase():
    tree = ET.parse(ROOT / "PicoBayRepairs.rbxlx")
    verify(tree.getroot())
    service, = (item for item in tree.iter("Item") if item.get("class") == "Script"
                and item.findtext("Properties/string[@name='Name']") == "Service")
    code = service.find("Properties/string[@name='Source']")
    hook = "session.model = Workshop.new(Catalog, Repairs, saved)"
    if code.text.count(hook) != 1:
        raise ValueError("Review the new player initialization before building a showcase")
    code.text = code.text.replace(hook, hook + SEED)
    path = ROOT / "build" / "PicoBayShowcase.rbxlx"
    path.parent.mkdir(exist_ok=True)
    tree.write(path, encoding="utf-8")
    print(f"Local Studio showcase ready at {path}")


if __name__ == "__main__":
    showcase()
