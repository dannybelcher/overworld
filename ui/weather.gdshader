shader_type canvas_item;

uniform vec2 scroll_speed = vec2(50.0, 200.0); // px/sec (x = slant, y = fall)
uniform vec2 camera_offset;

void fragment() {
    vec2 tex_size = vec2(textureSize(TEXTURE, 0));
    vec2 uv = UV;

    // Offset based on world position so it "sticks" to the world
    uv += camera_offset / tex_size;

    // Animate scrolling (works for both x and y now)
    uv += (TIME * scroll_speed) / tex_size;

    COLOR = texture(TEXTURE, uv);
}
