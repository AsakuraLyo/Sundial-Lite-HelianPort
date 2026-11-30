#version 330 compatibility

#define NETHER
// Helian look: minimum ambient light, see the BASIC_LIGHT_* options
#define BASIC_LIGHT vec3(NETHER_FOG_BRIGHTNESS * BASIC_LIGHT_NETHER)

#include "/programs/composite/Composite1.frag"
