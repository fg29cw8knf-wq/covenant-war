extends RefCounted
## (29 December, Gary: two answers "go off screen so you can't read it all", in a
## build the bot had passed.) Every word up on the screen, measured: is it on it,
## clear of its own box's edges, not cut short, and big enough to read.
##   const TextWatch = preload("res://tests/watch/text_watch.gd")
##   for f in TextWatch.faults(root, screen_rect): ...
## What's a Label, a Button or a RichTextLabel; and of what's drawn by hand
## (CardFace.text), whether any of it's written over other words (Corin's letter had
## every line on top of the first, and every measure of it was right).

const LEAST_PX := 17.0      # the smallest type, in UI units (1920 across), as drawn
const SLACK := 1.5


static func faults(root: Node, screen: Rect2, where := "") -> Array:
	var out: Array = []
	for n in showing(root):
		var c := n as Control
		if _faded(c):
			continue
		var words := ""
		if c is Label:
			words = (c as Label).text
		elif c is Button:
			words = (c as Button).text
		elif c is RichTextLabel:
			words = (c as RichTextLabel).get_parsed_text()
		if words.strip_edges() == "":
			continue
		var tag := "%s\"%s\"" % [where + ": " if where != "" else "", words.replace("\n", " ").left(48)]
		var r := words_rect(c)
		var clip := _clip(c, screen)
		var scroller := _scroller(c)
		# off the screen's sides, or out of its own window
		if r.position.x < clip.position.x - SLACK or r.end.x > clip.end.x + SLACK:
			out.append("%s runs off the %s by %d" % [tag, "left" if r.position.x < clip.position.x - SLACK else "right",
				roundi(maxf(clip.position.x - r.position.x, r.end.x - clip.end.x))])
		if scroller == null and (r.position.y < clip.position.y - SLACK or r.end.y > clip.end.y + SLACK):
			out.append("%s runs off the %s by %d" % [tag, "top" if r.position.y < clip.position.y - SLACK else "bottom",
				roundi(maxf(clip.position.y - r.position.y, r.end.y - clip.end.y))])
		var cut := _cut_short(c)
		if cut != "":
			out.append("%s %s" % [tag, cut])
		var px := _px(c) * c.get_global_transform().get_scale().y
		if px < LEAST_PX and words.length() > 2:
			out.append("%s is %.0f high: too small to read" % [tag, px])
	out.append_array(drawn_over(root, where))
	return out


## Words drawn by hand, one lot over another, in anything under `root`. (It has to be
## asked for once before it can see any: the first call only starts it looking.)
static func drawn_over(root: Node, where := "") -> Array:
	var out: Array = []
	if CardFace.seen == null:
		CardFace.seen = {}
		return out
	for ci in (CardFace.seen as Dictionary).keys():
		if not is_instance_valid(ci):
			CardFace.seen.erase(ci)
			continue
		var c := ci as CanvasItem
		if not c.is_visible_in_tree() or (c != root and not root.is_ancestor_of(c)):
			continue
		var ws: Array = CardFace.seen[ci][1]
		for i in ws.size():
			for j in range(i + 1, ws.size()):
				if ws[i][1] == ws[j][1] or String(ws[i][1]).strip_edges() == "" or String(ws[j][1]).strip_edges() == "":
					continue
				var a: Rect2 = ws[i][0]
				var b: Rect2 = ws[j][0]
				var least := minf(a.get_area(), b.get_area())
				if least > 0.0 and a.intersection(b).get_area() > least * 0.3:
					out.append("%s\"%s\" is written over \"%s\"" % [where + ": " if where != "" else "", String(ws[j][1]).left(40), String(ws[i][1]).left(40)])
	return out


## Everything under `root` that's showing (nothing under what's hidden is looked at:
## the shut menu's a thousand of them).
static func showing(root: Node) -> Array:
	var out: Array = []
	var todo: Array = [root]
	while not todo.is_empty():
		var n: Node = todo.pop_back()
		if n is CanvasItem and not (n as CanvasItem).visible:
			continue
		if n is CanvasLayer and not (n as CanvasLayer).visible:
			continue
		if n is Control:
			out.append(n)
		todo.append_array(n.get_children())
	return out


## Where its words are, on the screen.
static func words_rect(c: Control) -> Rect2:
	var s := c.size
	var at := Vector2.ZERO
	if c is Label and (c as Label).autowrap_mode == TextServer.AUTOWRAP_OFF and not (c as Label).clip_text:
		var l := c as Label
		var f := l.get_theme_font("font")
		var w := 0.0
		for line in l.text.split("\n"):
			w = maxf(w, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
		match l.horizontal_alignment:
			HORIZONTAL_ALIGNMENT_CENTER:
				at.x = (s.x - w) * 0.5
			HORIZONTAL_ALIGNMENT_RIGHT:
				at.x = s.x - w
		s.x = w
	return c.get_global_transform() * Rect2(at, s)


static func _px(c: Control) -> float:
	if c is RichTextLabel:
		return float(c.get_theme_font_size("normal_font_size"))
	if c is Label and (c as Label).label_settings != null:
		return float((c as Label).label_settings.font_size)
	return float(c.get_theme_font_size("font_size"))


## Words its own box leaves out.
static func _cut_short(c: Control) -> String:
	if c is RichTextLabel:
		var r := c as RichTextLabel
		if not r.scroll_active and not r.fit_content and r.get_content_height() > r.size.y + 3.0:
			return "is cut off: %d high in a box of %d" % [r.get_content_height(), int(r.size.y)]
		return ""
	if c is Label:
		var l := c as Label
		var f := l.get_theme_font("font")
		var px := l.get_theme_font_size("font_size")
		if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			if l.clip_text or l.text_overrun_behavior != TextServer.OVERRUN_NO_TRIMMING:
				var w := 0.0
				for line in l.text.split("\n"):
					w = maxf(w, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
				if w > l.size.x + SLACK:
					return "is cut off: %d wide in %d" % [int(w), int(l.size.x)]
		elif l.get_line_count() > l.get_visible_line_count() and (l.max_lines_visible > 0 or l.clip_text):
			return "is cut off: %d lines of %d" % [l.get_visible_line_count(), l.get_line_count()]
		return ""
	if c is Button:
		var b := c as Button
		var f2 := b.get_theme_font("font")
		var px2 := b.get_theme_font_size("font_size")
		var sb := b.get_theme_stylebox("normal")
		var inner := b.size - (sb.get_minimum_size() if sb != null else Vector2.ZERO)
		if b.icon != null:
			inner.x -= b.icon.get_width() if not b.expand_icon else b.size.y * 0.6
		if b.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w2 := f2.get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px2).x
			if w2 > inner.x + SLACK * 2.0:
				return "is cut off: %d wide in a button of %d" % [int(w2), int(inner.x)]
		else:
			var h := f2.get_multiline_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, inner.x, px2).y
			if h > inner.y + 4.0:
				return "is cut off: %d high in a button of %d" % [int(h), int(inner.y)]
	return ""


## The part of the screen it can be seen in: its windows' (clips and scrolls) and the screen.
static func _clip(c: Control, screen: Rect2) -> Rect2:
	var r := screen
	var p := c.get_parent()
	while p != null and p is Control:
		var pc := p as Control
		if pc.clip_contents or pc is ScrollContainer:
			var pr := pc.get_global_rect()
			if _scroller(c) == null:
				r = r.intersection(pr)
			else:
				r = Rect2(maxf(r.position.x, pr.position.x), r.position.y, minf(r.end.x, pr.end.x) - maxf(r.position.x, pr.position.x), r.size.y)
		p = p.get_parent()
	return r


static func _scroller(c: Control) -> ScrollContainer:
	var p := c.get_parent()
	while p != null and p is Control:
		if p is ScrollContainer and (p as ScrollContainer).vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			return p as ScrollContainer
		p = p.get_parent()
	return null


static func _faded(c: Control) -> bool:
	var a := 1.0
	var p: Node = c
	while p != null and p is CanvasItem:
		a *= (p as CanvasItem).modulate.a * (p as CanvasItem).self_modulate.a if p == c else (p as CanvasItem).modulate.a
		p = p.get_parent()
	return a < 0.05
