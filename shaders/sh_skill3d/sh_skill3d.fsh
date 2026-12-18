// RGB of flow.png = periodic turbulence, streaks and fracture ridges. Four tones supplied by style_ramp.
varying vec3 v_normal;
varying vec2 v_uv;
varying vec3 v_pos;
varying vec2 v_clock;
varying vec4 v_shape;
uniform vec4 u_sun; // sun direction + accessibility multiplier for flicker
uniform vec3 u_eye;
uniform vec4 u_hero;
uniform vec3 u_core;
uniform vec3 u_lit;
uniform vec3 u_body;
uniform vec3 u_dark;
uniform vec3 u_choices;
uniform vec4 u_fusion;
uniform vec3 u_partner;
void main(){
    float t=v_clock.x, seed=v_clock.y, kind=v_shape.x, k=v_shape.w;
    vec2 uv=v_uv;
    float v=uv.y;
    // Contact shadows have no animated surface or specular component.
    if(kind>14.5){
        gl_FragColor=vec4(u_dark*.27,v_shape.y*(1.-smoothstep(.08,1.,v)));
        return;
    }
    vec3 n=normalize(v_normal);
    float rim=1.0-abs(dot(normalize(u_eye-v_pos),n));
    float face=abs(dot(n,u_sun.xyz));
    vec3 tex=texture2D(gm_BaseTexture,fract(uv+vec2(seed*.13,-t*.58))).rgb;
    vec3 fine=texture2D(gm_BaseTexture,fract(uv*vec2(2.,1.65)+vec2(-.15*t,tex.r*.34-t*.94+seed))).rgb;
    float plume=.62*tex.r+.38*fine.g;
    float flicker=sin(23.*t+seed)*u_sun.w;
    float val=0., a=v_shape.y;
    if(kind<.5){
        // Ground wash: broken edge with very little contrast in the centre.
        float edge=1.-smoothstep(.72,1.,v+.12*(plume-.5));
        a*=edge*(.42+.4*plume+.18*fine.b);
        val=.2+.46*plume+tex.b*.25;
    }else if(kind<1.5){
        // The hotter base survives longer than the curled, wind-torn tip.
        float flame=(plume-.5)*1.46+.89-v*1.02+.14*k;
        val=flame+.25*rim-.16*v+.04*flicker;
        a*=smoothstep(-.045,.23,flame)*(1.-smoothstep(.77,1.,v));
    }else if(kind<2.5){
        // Cold glass: moving caustic inside, hard silhouette, specular ridge and midrib.
        vec3 crystal=texture2D(gm_BaseTexture,fract(uv*vec2(.65,.94)+seed*.07)).rgb;
        float vein=smoothstep(.86,1.,abs(uv.x*2.-1.));
        float keel=1.-smoothstep(0.,.048,abs(uv.x-.5));
        val=-.09+face*.31+rim*rim*.62+crystal.b*.29+tex.b*.15+vein*.55+keel*.33+v*.24+k*.22;
        a*=.59+.41*rim;
    }else if(kind<3.5){
        val=.48+.43*(1.-rim)+tex.g*.17+.06*flicker+k*.11;
        a*=.84+.16*tex.g;
    }else if(kind<4.5){
        float stripe=abs(uv.x*2.-1.);
        val=.63-.58*stripe+.29*plume;
        a*=(1.-smoothstep(.12,1.,stripe))*(.53+tex.r*.47)*smoothstep(0.,.09,v)*(1.-smoothstep(.76,1.,v));
    }else if(kind<5.5){
        val=.26+.4*face+.22*plume+.26*rim+k*.2;
    }else if(kind<6.5){
        // Coloured plasma sheath around a separate narrow, brilliant arc.
        float strand=abs(sin(uv.x*6.28318+t*.96+tex.r*1.52));
        val=.015+.22*plume+.085*flicker+.12*k+.36*pow(strand,10.);
        a*=smoothstep(.12,.48,plume)*(1.-.75*rim)*(.64+.36*strand);
    }else if(kind<7.5){
        // Hammered metal: specular flash travels across the edge.
        float glint=1.-smoothstep(.0,.13,abs(fract(.67*uv.x+.48*v-.82*t+seed)-.5));
        val=.025+.47*face+.22*plume+.44*rim*rim+.42*glint+.2*k;
        a*=.68+.32*face;
    }else if(kind<8.5){
        // Streams have their own bright travelling filament and a thinning fringe.
        float silk=1.-smoothstep(.03,.31,abs(uv.x-.5-.22*sin(v*6.+t*4.+seed)));
        val=.025+.26*rim+.26*tex.r+.36*silk+.2*tex.b+.17*k;
        a*=smoothstep(.14,.46,plume)*(.27+.67*silk+.22*rim);
    }else if(kind<9.5){
        // Moving seams and stationary stone faces.
        vec3 grain=texture2D(gm_BaseTexture,fract(uv+vec2(.31,.67)*seed)).rgb;
        val=.07+.37*face+.18*grain.r+.49*grain.b*(.64+.35*flicker)+.11*rim+.15*k;
    }else if(kind<10.5){
        // Celestial filament with a dark core, used for both light and shadow.
        val=.02+.17*face+.72*pow(rim,2.)+.34*tex.b+.26*plume+.15*k;
        a*=.6+.36*rim;
    }else if(kind<11.5){
        // Fine earth suspended over a continuous fracture. No repeated boulders.
        vec2 st=vec2(uv.x,uv.y*5.);
        float grit=texture2D(gm_BaseTexture,fract(st*2.7+vec2(.15*t+seed,tex.r*.22-.31*t))).g;
        float axis=abs(uv.x*2.-1.+(fine.r-.5)*.49);
        float fringe=1.-smoothstep(.06,.91,axis+.32*(.5-tex.r));
        float wisp=.51*tex.r+.31*grit+.18*fine.g;
        val=.18+.54*wisp+.26*grit-.28*(1.-smoothstep(.0,.13,axis));
        a*=fringe*smoothstep(.15,.64,wisp)*smoothstep(0.,.04,v)*(1.-smoothstep(.86,1.,v));
    }else if(kind<12.5){
        // White-hot core seen through a flowing crust.
        float lava=texture2D(gm_BaseTexture,fract(uv*vec2(3.,1.)+vec2(-t*.83,tex.r*.39))).b;
        val=.11+.69*(1.-rim)+.58*(plume-.35)+.3*lava+.06*flicker;
        a*=1.-.33*rim*rim;
    }else if(kind<13.5){
        float strand=abs(uv.x*2.-1.);
        val=1.07-.66*strand+.17*tex.g;
        a*=(1.-smoothstep(.05,1.,strand))*(1.-smoothstep(.48,1.,v))*(.8+.2*plume);
    }else{
        float thread=abs(uv.x*2.-1.);
        float pulse=sin(v*13.-t*4.+seed);
        val=.18+.42*plume+.41*(1.-thread)+.11*pulse+.26*k;
        a*=(1.-smoothstep(.33,1.,thread))*smoothstep(0.,.11,v)*(1.-smoothstep(.75,1.,v))*(.87+.13*pulse);

    }
    float d=plume*.72+fine.r*.28-v_shape.z;
    a*=smoothstep(-.075,.07,d);
    val+=.26*(1.-smoothstep(0.,.11,d))*step(.01,v_shape.z);
    // Work entirely inside the existing silhouette. Rank 3: hot spine or running crossbars.
    float axis=abs(2.*uv.x-1.);
    float baseValue=val;
    if(u_choices.x>0.)val+=.29*(1.-smoothstep(.06,.32,axis));
    if(u_choices.x<0.)val+=.29*step(.74,fract(4.*v-t*1.6));
    // Rank 6: two continuous veins or inward moving chevrons.
    if(u_choices.y>0.)val+=.32*(1.-smoothstep(.03,.15,abs(axis-.55)));
    if(u_choices.y<0.)val+=.32*step(.8,fract(3.*v+axis*.68+t*.94));
    // Rank 9: a pair of rolling pulses or bright crystal facets.
    if(u_choices.z>0.)val+=.28*step(.74,fract(v*2.-t*.79+tex.r*.23));
    if(u_choices.z<0.)val+=.34*step(.67,fine.b)*(.45+.55*rim);
    val=min(val,baseValue+.39);
    vec3 col=mix(u_dark,u_body,smoothstep(.0,.42,val));
    col=mix(col,u_lit,smoothstep(.4,.8,val));
    col=mix(col,u_core,smoothstep(.74,1.1,val));
    if(u_fusion.w>0.){
        // A second material runs through both spells. Its coverage grows one step per rank.
        float braid=uv.x*2.+v*u_fusion.x+t*(.4+.033*u_fusion.w);
        if(u_fusion.y>0.)braid+=tex.r*.62;
        if(u_fusion.y<0.)braid+=floor(v*7.)*.32;
        float band=abs(fract(braid)-.5);
        float width=.045+u_fusion.w*.014;
        if(u_fusion.z>0.)band=min(band,abs(fract(braid+.48)-.5));
        if(u_fusion.z<0.)band=abs(band-.22);
        col=mix(col,u_partner,.66*(1.-smoothstep(width,width+.045,band)));
    }
    // A soft opening along the sightline keeps the hero readable even inside a burst.
    if(u_hero.w>.5){
        float dist=length(cross(v_pos-u_hero.xyz,normalize(u_eye-u_hero.xyz)));
        a*=smoothstep(8.,30.,dist);
    }
    gl_FragColor=vec4(col,clamp(a,0.,1.));
}
