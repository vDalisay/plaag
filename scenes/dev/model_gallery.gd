extends Node3D

const BASE := "res://Assets/characters/"
const MODELS := ["peasant_man", "peasant_woman", "guard", "rat_catcher",
    "plague_doctor", "terrier", "cat", "lead_rat"]
const LOOPING := ["idle", "walk", "run", "feed"]
const GAP := 3.65
const ADULT_INK := Color(0.06, 0.05, 0.04)
const PUP_SEPIA := Color(0.46, 0.38, 0.30)
const HURT_RED := Color(0.72, 0.12, 0.10)
var captions: Array[Dictionary] = []


func asset(key: String) -> Node3D:
    var scene := load(BASE + key + "/" + key + ".glb") as PackedScene
    return scene.instantiate() as Node3D


func _ready() -> void:
    var camera := $Camera3D as Camera3D
    camera.position = Vector3(0, 40, 0) + Vector3(0, 0, 40 * tan(deg_to_rad(28)))
    camera.look_at(Vector3.ZERO)
    for row in MODELS.size():
        populate_row(MODELS[row], row)
    populate_swarm()
    resize_gallery()
    get_viewport().size_changed.connect(resize_gallery)
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--screenshot="):
            capture.call_deferred(arg.trim_prefix("--screenshot="))


func resize_gallery() -> void:
    var viewport_size := get_viewport().get_visible_rect().size
    $Camera3D.size = maxf(24.8, 39.8 * viewport_size.y / viewport_size.x)
    for entry in captions:
        var label := entry.label as Label
        var screen := ($Camera3D as Camera3D).unproject_position(entry.point)
        label.position = screen - Vector2(label.size.x * 0.5, 0)


func caption(value: String, point: Vector3, heading := false) -> void:
    var label := Label.new()
    label.text = value
    label.add_theme_font_size_override("font_size", 16 if heading else 12)
    label.add_theme_color_override("font_color", Color("#f2e4c9"))
    label.add_theme_constant_override("outline_size", 4)
    label.add_theme_color_override("font_outline_color", Color("#33291e"))
    $Captions.add_child(label)
    label.reset_size()
    captions.append({"label":label, "point":point})


func populate_row(key: String, row: int) -> void:
    var probe := asset(key)
    var player := probe.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
    var clips: Array[StringName] = []
    for first in ["idle", "walk", "run"]:
        if player.has_animation(first):
            clips.append(first)
    for clip in player.get_animation_list():
        if clip not in clips and clip not in ["RESET", "hurt", "death"]:
            clips.append(clip)
    for last in ["hurt", "death"]:
        if player.has_animation(last):
            clips.append(last)
    probe.free()
    var z := -11.5 + row * 3.34
    caption(key.capitalize(), Vector3(-17.3, 0, z), true)
    for i in clips.size():
        var model := asset(key)
        model.position = Vector3(-13.1 + i * GAP, 0, z)
        model.rotation.y = PI + 0.46
        add_child(model)
        var clip := clips[i]
        var item := {"club_overhead":"club","broom_sweep":"broom","torch_thrust":"torch"}.get(clip, "") as String
        if not item.is_empty():
            var skeleton := model.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
            var attachment := BoneAttachment3D.new()
            skeleton.add_child(attachment)
            attachment.bone_name = "Grip1"
            attachment.add_child(asset(item))
        player = model.find_children("*", "AnimationPlayer", true, false)[0]
        if clip in LOOPING:
            player.play(clip)
        else:
            # A private copy lets the gallery hold then repeat each ending.
            var take := player.get_animation(clip).duplicate() as Animation
            take.length += 0.45
            take.loop_mode = Animation.LOOP_LINEAR
            var library := AnimationLibrary.new()
            library.add_animation(clip,take)
            player.add_animation_library("gallery",library)
            player.play("gallery/" + clip)
        player.advance(0.035 * (i % 3))
        caption(clip.replace("_"," "), model.position + Vector3(0,0,0.72))


func populate_swarm() -> void:
    var source := asset("swarm_rat")
    var mesh_node := source.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_colors = true
    mm.mesh = mesh_node.mesh
    mm.instance_count = 300
    source.free()
    var display := MultiMeshInstance3D.new()
    display.multimesh = mm
    var material := ShaderMaterial.new()
    material.shader = preload("res://shaders/swarm_rat_vat.gdshader")
    material.set_shader_parameter("run_offsets", load(BASE+"swarm_rat/swarm_rat_vat.png"))
    display.material_override = material
    display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    add_child(display)
    var rng := RandomNumberGenerator.new()
    rng.seed = 1347
    for i in 300:
        var t := float(i % 25) / 24.0
        var p := Vector3(4.4 + t*13.7, 0, 4.6 + floori(i/25.0)*0.63 + sin(t*TAU)*0.65)
        p += Vector3(rng.randf_range(-0.16,0.16), 0, rng.randf_range(-0.14,0.14))
        var size := 0.54 if i%5==0 else 0.92
        var basis := Basis(Vector3.UP,-1.57 + 0.30*cos(t*TAU) + rng.randf_range(-0.24,0.24))
        mm.set_instance_transform(i, Transform3D(basis.scaled(Vector3.ONE*size),p))
        mm.set_instance_color(i, HURT_RED if i%19==0 else PUP_SEPIA if i%5==0 else ADULT_INK)
    caption("Swarm rat   /   300 instances",Vector3(11.3,0,12.35),true)


func capture(path: String) -> void:
    await get_tree().create_timer(0.45).timeout
    for node in find_children("*", "AnimationPlayer", true, false):
        var player := node as AnimationPlayer
        var clip := player.current_animation.get_file()
        var sample := 1.0 if clip=="death" else 0.25 if clip in ["walk","run"] else 0.62
        player.seek(player.get_animation(clip).length * sample, true)
        player.pause()
    await RenderingServer.frame_post_draw
    var result := get_viewport().get_texture().get_image().save_png(path)
    if result != OK:
        push_error("Gallery capture failed: " + error_string(result))
    get_tree().quit(0 if result == OK else 1)

