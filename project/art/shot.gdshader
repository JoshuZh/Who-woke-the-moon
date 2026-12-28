shader_type spatial;
render_mode cull_back, specular_disabled, shadows_disabled;
stencil_mode write, compare_always, 1;       // leaves a mark, so what can hurt you is drawn over it (glow and flat)
#define SHOT
#include "res://art/creature.gdshaderinc"
