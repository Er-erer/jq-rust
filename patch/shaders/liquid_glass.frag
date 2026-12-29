#include <flutter/runtime_effect.glsl>
// Liquid glass: clear centre, slight frost, strong edge refraction.
// Parameters learned from Operit's liquidGlass/waterGlass theme effects
// (clear glass, edge bending, specular rim); implementation is original.
uniform vec2 uSize;
uniform vec2 uOrigin;
uniform vec2 uRegionSize;
uniform float uDpr;
uniform float uRadius;
uniform float uDark;
uniform float uRefraction;
uniform sampler2D uBackdrop;
out vec4 fragColor;
float sat(float x){return clamp(x,0.0,1.0);}
vec4 tap(vec2 at){return texture(uBackdrop,clamp(at/uSize,vec2(0),vec2(1)));}
void main(){
  vec2 frag=FlutterFragCoord().xy;
  vec2 p=(frag-uOrigin-uRegionSize*.5)/uDpr;
  vec2 halfSize=uRegionSize*.5/uDpr;
  float radius=min(uRadius,min(halfSize.x,halfSize.y));
  vec2 core=max(halfSize-vec2(radius),vec2(0));
  vec2 delta=p-clamp(p,-core,core);
  float len=max(length(delta),.0001);
  float d=len-radius;
  vec2 normal=delta/len;
  // Edge band ~18dp: displacement grows toward rim, centre stays clear.
  float edge=pow(sat(1.0-(-d)/18.0),2.0);
  vec2 sampleAt=frag-normal*edge*uRefraction*uDpr;
  // Slight frost: 5-tap blur, stronger away from centre is unnecessary.
  float b=2.2*uDpr;
  vec4 c=tap(sampleAt)*.4+tap(sampleAt+vec2(b,0))*.15+tap(sampleAt-vec2(b,0))*.15
        +tap(sampleAt+vec2(0,b))*.15+tap(sampleAt-vec2(0,b))*.15;
  // Specular rim on top/bottom edges, faint side darkening. No colour tint.
  float rim=sat(1.0-abs(d+1.0)/2.0);
  float spec=rim*pow(abs(normal.y),1.5)*mix(.55,.35,uDark);
  float side=pow(abs(normal.x),8.0)*sat(1.0-abs(d)/2.0);
  vec3 color=c.rgb*(1.0-side*.18);
  color=mix(color,vec3(mix(1.0,.9,uDark)),spec*.7);
  fragColor=vec4(color,c.a);
}
