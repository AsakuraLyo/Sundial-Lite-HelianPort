#version 330 compatibility

// Helian look: minimum ambient light, see the BASIC_LIGHT_* options
#define BASIC_LIGHT (END_LIGHT_COLOR * BASIC_LIGHT_END)

#include "/programs/deferred/Deferred12.frag"
