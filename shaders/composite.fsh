#version 330 compatibility

#define SHADOW_AND_SKY
// Helian look: minimum ambient light, see the BASIC_LIGHT_* options
#define BASIC_LIGHT vec3(BASIC_LIGHT_OVERWORLD)

#include "/programs/composite/Composite0.frag"
