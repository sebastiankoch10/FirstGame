// Skill bodies use the world axes of the level. Retain the same choreography in a flat test room.
attribute vec3 in_Position;
attribute vec3 in_Normal;
attribute vec4 in_Colour;
attribute vec2 in_TextureCoord;
uniform vec4 u_motion; // age, seed, displacement, flat
uniform vec4 u_shape;  // material, opacity, erosion, phase
varying vec3 v_normal;
varying vec2 v_uv;
varying vec3 v_pos;
// A GameMaker uniform handle addresses one shader stage. Carry shared data through the vertex output.
varying vec4 v_shape;
varying vec2 v_clock;

float hash1(float x){return fract(sin(x*12.73)*4375.13);}
void main(){
    vec3 p=in_Position;
    float t=u_motion.x, seed=u_motion.y, amp=u_motion.z, v=in_TextureCoord.y;
    float m=u_shape.x;
    // The stone wave starts narrow and gains width over its actual travel distance.
    if(amp<0.){
        float arc=(v-.5)*(-2.*amp);
        p.xy=length(p.xy)*vec2(cos(arc),sin(arc));amp=0.;
    }
    if(m>0.5 && m<1.5){
        float w=sin(t*12.0+seed+8.0*v);
        p.xy+=amp*v*vec2(w,cos(seed*2.0+6.0*v-9.0*t))*.36;
        p.z*=1.0+amp*(.075*w+.055*sin(seed+5.0*p.x+t*18.0));
    }
    if((m>2.5 && m<3.5) || (m>5.5 && m<6.5)){
        float s=floor(t*21.0)+seed;
        float j=floor(v*32.0+.5);
        // Long bends under short forks. The ends remain pinned to the live ray.
        float d=sin(3.141593*v);
        p.y+=amp*d*(sin(18.84956*v+s)+1.2*(hash1(j+s*27.0)-.5));
        p.z+=amp*d*(hash1(j+s*17.0)-.5);
    }
    if(m>7.5 && m<8.5){
        float lift=sin(t*5.2+seed+v*9.4+in_TextureCoord.x*5.);
        p.z+=lift*.13*amp;
        p.xy*=1.+lift*.042*amp;
    }
    if(m>10.5 && m<11.5){
        float drift=sin(14.*v-t*4.5+seed)+.43*sin(35.*v+t*5.+seed);
        p.y+=.13*drift;
        p.z+=sin(v*3.141593)*(.48+.19*drift);
    }
    if(m>13.5 && m<14.5){
        // Each strip bends away from the torso and tapers at both ends.
        float swell=sin(v*3.141593);
        p.y=.81+.19*swell+(.031+.096*swell)*p.y+.021*sin(v*9.-t*4.+seed);
    }
    vec4 w=gm_Matrices[MATRIX_WORLD]*vec4(p,1.0);
    vec3 a=gm_Matrices[MATRIX_WORLD][0].xyz;
    vec3 b=gm_Matrices[MATRIX_WORLD][1].xyz;
    vec3 c=gm_Matrices[MATRIX_WORLD][2].xyz;
    v_normal=normalize(in_Normal.x*a/max(dot(a,a),.00001)+in_Normal.y*b/max(dot(b,b),.00001)+in_Normal.z*c/max(dot(c,c),.00001)+vec3(0.,0.,.000001));
    v_pos=w.xyz;
    if(u_motion.w>.5){w.y+=w.z*.82;w.z=0.0;}
    v_uv=in_TextureCoord;v_shape=u_shape;v_clock=u_motion.xy;
    gl_Position=gm_Matrices[MATRIX_PROJECTION]*(gm_Matrices[MATRIX_VIEW]*w);
}
