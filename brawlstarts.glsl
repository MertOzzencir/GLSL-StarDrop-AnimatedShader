//smoothstep
vec2 corners[12];

vec2 within(vec2 uv,vec4 rect){
    return(uv-rect.xy)/(rect.zw-rect.xy);
}

float remap(float value,float map1,float map2,float range1,float range2)
{
    return((value-map1)/(map2-map1))*(range2-range1)+range1;
}
vec2 Lerp(vec2 a,vec2 b,float t){
    return a+(b-a)*t;
}
vec4 Face(vec2 uv){
    uv*=1.5;
    vec4 col=vec4(0.);
    vec4 faceColor=vec4(vec3(1.,.78,.2)*2.,1);
    faceColor=mix(vec4(vec3(1.,.78,.2)*1.,1),vec4(vec3(1.,.78,.2)*2.,1),-uv.x+uv.y*1.2);
    vec4 outlineColor=vec4(0.,0.,0.,1.);
    vec4 outlineColor2=vec4(1.);
    vec4 eyeHightLight=vec4(1.,.78,.2,1.)*1.2;
    float d=length(uv);
    float hightLightD=length(uv-vec2(-.075,.125));
    float eye1=length(uv-vec2(.088,.035));
    float eye2=length(uv-vec2(-.088,.035));
    vec2 mouthUV=within(uv,vec4(-.2,-.13,.2,-.08));
    mouthUV-=.5;
    mouthUV.x*=3.;
    mouthUV.y*=.38;
    float mouth=length(mouthUV);
    col=mix(col,outlineColor2,smoothstep(.22,.21999,d));
    col=mix(col,outlineColor,smoothstep(.211,.2109,d));
    col=mix(col,eyeHightLight,smoothstep(.205,.204,d));
    col=mix(col,faceColor,smoothstep(.2,.199,d));
    col=mix(col,eyeHightLight,smoothstep(.068,.063,eye1));
    col=mix(col,vec4(0.,0.,0.,1.),smoothstep(.065,.06,eye1));
    col=mix(col,eyeHightLight,smoothstep(.068,.063,eye2));
    col=mix(col,vec4(0.,0.,0.,1.),smoothstep(.065,.06,eye2));
    col=mix(col,vec4(1.,1.,1.,1.),hightLightD<.035?1.:0.);
    col=mix(col,vec4(0.,0.,0.,1.),smoothstep(.5,.45,mouth));
    col=mix(col,faceColor,smoothstep(.5,.49,mouth)*step(-.075,uv.y));
    return col;
}
vec4 Hexagon(vec2 uv){
    float angle=-iTime;
    float c=cos(angle);
    float s=sin(angle);
    uv=vec2(uv.x*c-uv.y*s,uv.x*s+uv.y*c);
    vec4 col=vec4(0.);
    vec4 corner=vec4(0.);
    vec4 inner=vec4(0.);
    vec4 innerLine=vec4(0.);
    float radius=.3;
    float brightnessValues[6];
    brightnessValues[0]=1.15;
    brightnessValues[1]=2.;
    brightnessValues[2]=1.15;
    brightnessValues[3]=.95;
    brightnessValues[4]=.65;
    brightnessValues[5]=.95;
    
    for(int i=0;i<6;i++){
        float angle=radians(60.*float(i)+30.);
        float angle2=radians(60.*float(i+1)+30.);
        vec2 corner=vec2(cos(angle),sin(angle))*radius;
        vec2 corner2=vec2(cos(angle2),sin(angle2))*radius;
        vec2 midpoint=(corner+corner2)*.5;
        vec2 direction=vec2(0.)-midpoint;
        direction=normalize(direction);
        midpoint=midpoint+direction*radius*.1;
        corners[i*2]=corner;
        corners[i*2+1]=midpoint;
    }
    float steps=100.;
    for(int i=0;i<6;i++){
        vec2 a=corners[i];
        vec2 b=corners[(i+1)%12];
        for(int i=0;i<12;i++){
            vec2 a=corners[i];
            vec2 b=corners[(i+1)%12];
            for(float j=0.;j<steps;j++){
                vec2 p=Lerp(a,b,j/steps);
                if(length(uv-p)<.01){
                    corner=vec4(0.,0.,0.,1.);
                }
            }
        }
        
        bool inside=true;
        for(int i=0;i<12;i++){
            vec2 a=corners[i];
            vec2 b=corners[(i+1)%12];
            vec2 center=vec2(0.);
            
            bool inTriangle=true;
            
            vec2 edge1=b-a;
            if(dot(vec2(-edge1.y,edge1.x),uv-a)<0.)inTriangle=false;
            
            vec2 edge2=center-b;
            if(dot(vec2(-edge2.y,edge2.x),uv-b)<0.)inTriangle=false;
            
            vec2 edge3=a-center;
            if(dot(vec2(-edge3.y,edge3.x),uv-center)<0.)inTriangle=false;
            
            if(inTriangle){
                inner=vec4(vec3(1.,.78,.2)*brightnessValues[i/2],1.);
            }
        }
    }
    col=mix(col,corner,corner.a);
    col=mix(col,inner,inner.a);
    col=mix(col,innerLine,innerLine.a);
    return col;
}

vec4 Star(vec2 uv){
    
    vec4 col=vec4(0.);
    
    col=mix(col,Hexagon(uv),Hexagon(uv).a);
    col=mix(col,Face(uv),Face(uv).a);
    return col;
}

void mainImage(out vec4 fragColor,in vec2 fragCoord)
{
    vec2 uv=fragCoord.xy/iResolution.xy;
    uv-=.5;
    uv.x*=iResolution.x/iResolution.y;
    fragColor=Star(uv);
    
}
