extends Node
func _ready() -> void:
	var p: Array = LorePages.problems() + Pantheon.problems()
	for x in p:
		print("LORE: ", x)
	Game.new_game("Rowan", "")
	var n := 0
	var words := 0
	for id in LorePages.PEOPLE.keys() + LorePages.GODS.keys():
		for r in LorePages._rows(id):
			n += 1
			words += String(r[1]).split(" ").size()
			for c in [String(r[0])] + ([String(r[2])] if r.size() > 2 else []):
				LedgerEntries.check(c)
	print("LORE: %d pages, %d paragraphs, %d words, %d problems" % [LorePages.PEOPLE.size() + LorePages.GODS.size(), n, words, p.size()])
	print("bram now: ", LorePages.page("bram").size(), " more: ", LorePages.more("bram"), " | ledger: ", LorePages.ledger_line("bram"))
	for f in ["corin_letter", "corin_sheet"]:
		Game.set_flag(f)
	print("corin: ", LorePages.page("corin").size())
	Game.set_flag("corin_truth")
	print("corin after truth: ", LorePages.page("corin").size(), " ", LorePages.page("corin")[-1].left(40))
	get_tree().quit()
