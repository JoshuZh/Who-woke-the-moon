shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, depth_draw_always, blend_mix;
stencil_mode write, compare_always, 2;
// First: how deep your hero is, for through.gdshader, and where, for halo.gdshader
#define THROUGH
#define MASK
#include "res://art/creature.gdshaderinc"
