#version 330 compatibility

#define THE_END
// Helian look: minimum ambient light, see the BASIC_LIGHT_* options
#define BASIC_LIGHT (END_LIGHT_COLOR * BASIC_LIGHT_END)

#include "/programs/composite/Composite1.frag"
