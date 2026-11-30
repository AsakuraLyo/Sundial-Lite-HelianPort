#version 330 compatibility

// Helian look: minimum ambient light, see the BASIC_LIGHT_* options
#define BASIC_LIGHT vec3(NETHER_FOG_BRIGHTNESS * BASIC_LIGHT_NETHER)

#include "/programs/deferred/Deferred12.frag"
