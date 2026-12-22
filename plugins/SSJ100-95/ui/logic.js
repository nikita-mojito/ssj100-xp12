(function (root) {
  'use strict';
  const AFM = root.EFB_AFM || (typeof require === 'function' ? require('./afm_data.js') : null);
  const CG = [12,15,18,21,24,27,30,33,36];
  const TRIM_MASS = [28000,30000,32000,34000,36000,38000,40000,42000,44000,45880];
  const TRIM = [
    [[-1.9,-1.3,-.7,-.2,.5,.9,null,null,null],[-2.4,-1.7,-1.1,-.4,.3,.9,.9,.9,.9],[-2.7,-2,-1.3,-.6,.1,.8,.9,.9,.9],[-3.1,-2.4,-1.6,-.9,-.2,.7,.9,.9,.9],[-3.3,-2.6,-1.9,-1.1,-.4,.4,.9,.9,.9],[-3.6,-2.9,-2.1,-1.3,-.5,.3,.9,.9,.9],[-4,-3.2,-2.5,-1.6,-.7,.2,.9,.9,.9],[-4.2,-3.5,-2.7,-1.8,-1,0,.9,.9,.9],[-4.5,-3.8,-2.9,-2,-1.2,-.3,.7,.9,.9],[-4.7,-3.9,-3.1,-2.3,-1.4,-.5,.4,.9,.9]],
    [[-2.4,-1.9,-1.2,-.5,.1,.7,null,null,null],[-2.9,-2.2,-1.5,-.8,-.1,.5,.9,.9,.9],[-3.2,-2.6,-1.9,-1.2,-.4,.3,.9,.9,.9],[-3.6,-2.9,-2.2,-1.4,-.6,.1,.8,.9,.9],[-3.8,-3.1,-2.4,-1.6,-.8,0,.7,.9,.9],[-4.2,-3.4,-2.7,-1.9,-1.1,-.3,.5,.9,.9],[-4.5,-3.7,-2.9,-2.1,-1.3,-.4,.4,.9,.9],[-4.7,-3.9,-3.1,-2.3,-1.5,-.6,.3,.9,.9],[-5,-4.2,-3.4,-2.6,-1.8,-.8,.1,.9,.9],[-5,-4.4,-3.6,-2.8,-1.9,-1.1,-.1,.8,.9]]
  ];
  const VREF_MASS = [24000,26000,28000,30000,32000,34000,36000,38000,40000,42000,44000,46000];
  const VREF = [[152,132,118,116,114,112],[158,138,122,118,118,115],[164,143,127,122,123,119],[170,148,131,127,127,123],[176,152,136,131,131,128],[181,156,140,135,135,131],[187,161,144,139,139,135],[192,165,148,142,143,139],[198,169,152,146,147,143],[203,173,156,150,150,146],[208,176,160,153,154,150],[212,180,164,157,157,153]];
  const FWD_CG = [[27400,14.30],[27830,11.97],[41000,12],[46055,12]];
  const AFT_CG = [[27400,17.30],[29400,29.10],[30150,33.40],[32600,35],[36730,35],[37500,36.05],[41000,36],[42184,35.95],[43700,34.35],[45880,32.10],[46055,32]];
  const ZFW_AFT_CG = [[27400,17.30],[29400,29.10],[35830,30.96],[39150,32.58],[40000,31.70]];
  function bracket(values,value) {
    if (!values.length || !Number.isFinite(value)) return null;
    if (values.length===1) return Math.abs(value-values[0])<1e-7?[0,0]:null;
    if (value<values[0] || value>values[values.length-1]) return null;
    for (let i=0;i<values.length-1;i++) if (value<=values[i+1]) return [i,(value-values[i])/(values[i+1]-values[i])];
    return [values.length-1,0];
  }
  const mix=(a,b,f)=>a+(b-a)*f;
  const rounded=v=>Math.floor(v+.5);
  function trimAtMass(row,cg) {
    const b=bracket(CG,cg); if (!b) return null;
    const [i,f]=b,a=row[i],next=row[Math.min(i+1,row.length-1)];
    return a==null || next==null ? null : mix(a,next,f);
  }
  function trim(mass,flaps,cg) {
    if (![1,2].includes(flaps)) return null;
    const b=bracket(TRIM_MASS,mass); if (!b) return null;
    const [i,f]=b,rows=TRIM[flaps-1],a=trimAtMass(rows[i],cg),next=trimAtMass(rows[Math.min(i+1,rows.length-1)],cg);
    return a==null || next==null ? null : Math.round(mix(a,next,f)*10)/10;
  }
  function takeoff(mass,flaps,cg,ratio) {
    if (mass<24000 || mass>45880 || ![1,2].includes(flaps)) return null;
    let vr,v2;
    if (flaps===1) { const f=Math.max(0,(mass-30666.6667)/(46000-30666.6667));vr=126+30*f;v2=vr+2; }
    else { const f=Math.max(0,(mass-37500)/(46000-37500));vr=125+14*f;v2=129+13.5*f; }
    const r=ratio==null?1:ratio;
    if (!Number.isFinite(r) || r<.7 || r>1) return null;
    return {v1:rounded(vr*r),vr:rounded(vr),v2:rounded(v2),trim:trim(mass,flaps,cg)};
  }
  function vref(mass,flaps) {
    if (!Number.isInteger(flaps) || flaps<1 || flaps>6) return null;
    const b=bracket(VREF_MASS,mass);if (!b)return null;
    const [i,f]=b,a=VREF[i][flaps-1],next=VREF[Math.min(i+1,VREF.length-1)][flaps-1];
    return rounded(mix(a,next,f));
  }
  function interpolate(points,value) {
    const xs=points.map(p=>p[0]),b=bracket(xs,value);if(!b)return null;
    const [i,f]=b,a=points[i],next=points[Math.min(i+1,points.length-1)];return mix(a[1],next[1],f);
  }
  function masses(s) {
    const zfw=s.emptyWeight+s.PW+s.CW,tow=zfw+s.NF-s.PF;
    return {zfw,tow,ldw:tow-s.TF};
  }
  function fmt(value,digits=0) { return Number.isFinite(Number(value)) ? Number(value).toFixed(digits) : '—'; }
  function clamp(value,min,max) { return Math.max(min,Math.min(max,value)); }
  function axisValue(axis,value) {
    const values=axis.map(p=>p[0]),b=bracket(values,value);if(!b)return null;
    const [i,f]=b,j=Math.min(i+1,axis.length-1);return mix(axis[i][1],axis[j][1],f);
  }
  function inverseAxis(axis,coordinate) {
    const points=axis.map(p=>[p[1],p[0]]).sort((a,b)=>a[0]-b[0]);
    return axisValue(points,coordinate);
  }
  function curveValue(curve,value,column) {
    const other=1-column;
    for(let i=0;i<curve.length-1;i++) {
      const a=curve[i],b=curve[i+1],lo=Math.min(a[column],b[column]),hi=Math.max(a[column],b[column]);
      // A few PDF axis labels are rounded by less than 0.001 graph units.
      if(value<lo-.01 || value>hi+.01 || Math.abs(b[column]-a[column])<1e-9) continue;
      const v=Math.max(lo,Math.min(hi,value));
      return mix(a[other],b[other],(v-a[column])/(b[column]-a[column]));
    }
    return null;
  }
  const xAtY=(curve,y)=>curveValue(curve,y,1);
  const yAtX=(curve,x)=>curveValue(curve,x,0);
  function familyAtX(curves,values,x,value) {
    const exact=values.indexOf(value);
    if(exact>=0)return yAtX(curves[exact],x);
    const b=bracket(values,value);if(!b)return null;
    const [i,f]=b,j=Math.min(i+1,curves.length-1),a=yAtX(curves[i],x),c=yAtX(curves[j],x);
    return a==null||c==null?null:mix(a,c,f);
  }
  function transferY(y,curves,values,refX,actualX) {
    if(y==null||refX==null||actualX==null)return null;
    if(Math.abs(refX-actualX)<1e-9)return y;
    const rows=[];
    for(let i=0;i<curves.length;i++) {
      const reference=yAtX(curves[i],refX);
      if(reference!=null)rows.push({reference,actual:yAtX(curves[i],actualX),curve:curves[i]});
    }
    rows.sort((a,b)=>a.reference-b.reference);
    const b=bracket(rows.map(r=>r.reference),y);if(!b)return null;
    const [i,f]=b,j=Math.min(i+1,rows.length-1);
    function actual(row) {
      if(row.actual!=null)return row.actual;
      const other=rows[j===i?Math.max(0,i-1):j];
      const a=yAtX(other.curve,refX),c=yAtX(row.curve,refX),d=yAtX(other.curve,actualX);
      return a==null||c==null||d==null||Math.abs(c-a)<1e-9?null:mix(row.reference,d,(row.reference-a)/(c-a));
    }
    const a=actual(rows[i]),c=actual(rows[j]);return a==null||c==null?null:mix(a,c,f);
  }
  function transferStageX(x,stage,reference,actual) {
    if(x==null)return null;
    if(reference===actual)return x;
    const refY=axisValue(stage.referenceY,reference),actualY=axisValue(stage.referenceY,actual);
    if(refY==null||actualY==null)return null;
    const rows=[];
    for(const curve of stage.curves) {
      const xr=xAtY(curve,refY);if(xr!=null)rows.push({xr,curve});
    }
    rows.sort((a,b)=>a.xr-b.xr);
    const b=bracket(rows.map(r=>r.xr),x);if(!b)return null;
    const [i,f]=b,j=Math.min(i+1,rows.length-1),a=xAtY(rows[i].curve,actualY),c=xAtY(rows[j].curve,actualY);
    return a==null||c==null?null:mix(a,c,f);
  }
  function correctionStage(graph,key) {
    return {referenceY:graph[key+'Y'],curves:graph[key+'Curves']};
  }
  function frictionFactor(graph,mu) {
    if(!Number.isFinite(mu)||mu<.3||mu>.6)return null;
    if(Math.abs(mu-.6)<1e-9)return 1;
    const y=yAtX(graph.curve,axisValue(graph.x,mu));return y==null?null:inverseAxis(graph.y,y);
  }
  function correctedTakeoff(input) {
    if(!AFM)return null;
    const tora=Number(input.tora),clearway=Number(input.clearway)||0,stopway=Number(input.stopway)||0;
    if(!(tora>0)||clearway<0||stopway<0)return null;
    const wind=-Number(input.headwindMs||0),slope=Number(input.slope),bleed=Number(input.bleed)||0;
    let cx=axisValue(AFM.continued.x,tora),rx=axisValue(AFM.rejected.x,tora+stopway);
    const stages=[['clearway',0,clearway],['wind',0,wind],['slope',0,slope],['bleed',0,bleed]];
    for(const [key,reference,actual] of stages) {
      cx=transferStageX(cx,correctionStage(AFM.continued,key),reference,actual);
      if(key!=='clearway')rx=transferStageX(rx,correctionStage(AFM.rejected,key),reference,actual);
      if(cx==null||rx==null)return null;
    }
    let continued=inverseAxis(AFM.continued.x,cx),rejected=inverseAxis(AFM.rejected.x,rx);
    const friction=input.friction==null?.6:Number(input.friction),factor=frictionFactor(AFM.frictionTakeoff,friction);
    if(continued==null||rejected==null||factor==null)return null;
    rejected*=factor;
    return {tora,clearway,stopway,toda:tora+clearway,asda:tora+stopway,continued,rejected,frictionFactor:factor};
  }
  function balancedField(flaps,corrected) {
    const g=AFM&&AFM.balanced[String(flaps)];if(!g||!corrected)return null;
    const x=axisValue(g.x,corrected.rejected),y=axisValue(g.y,corrected.continued);
    if(x==null||y==null)return null;
    const rows=g.distanceCurves.map((curve,i)=>({distance:g.distances[i],y:yAtX(curve,x)})).filter(r=>r.y!=null).sort((a,b)=>a.y-b.y);
    const b=bracket(rows.map(r=>r.y),y);if(!b)return null;
    const [i,f]=b,j=Math.min(i+1,rows.length-1),distance=mix(rows[i].distance,rows[j].distance,f);
    const ratios=g.ratioCurves.map((curve,i)=>({ratio:.7+i*.05,x:xAtY(curve,y)})).filter(r=>r.x!=null).sort((a,b)=>a.x-b.x);
    const rb=bracket(ratios.map(r=>r.x),x);if(!rb)return null;
    const [ri,rf]=rb,rj=Math.min(ri+1,ratios.length-1),ratio=mix(ratios[ri].ratio,ratios[rj].ratio,rf);
    return {distance,ratio};
  }
  function requiredTakeoff(flaps,mass,oat,pressureAltitude) {
    const g=AFM&&AFM.takeoffRequired[String(flaps)];if(!g)return null;
    const x=axisValue(g.oatX,oat),refX=g.massCurves[0][0][0],actualX=mass===g.refMass*1000?refX:axisValue(g.massX,mass/1000);
    if(x==null||refX==null||actualX==null)return null;
    const y=familyAtX(g.altitudeCurves,g.altitudes,x,pressureAltitude);if(y==null)return null;
    const corrected=transferY(y,g.massCurves,g.massCurves.map((_,i)=>i),refX,actualX);
    return corrected==null?null:inverseAxis(g.y,corrected);
  }
  function requiredLanding(flaps,mass,oat,pressureAltitude,headwindMs,slope,factor,friction) {
    const g=AFM&&AFM.landing[String(flaps)];if(!g)return null;
    const x=axisValue(g.oatX,oat);if(x==null)return null;
    let y=familyAtX(g.altitudeCurves,g.altitudes,x,pressureAltitude);if(y==null)return null;
    const stages=[['mass',mass],['wind',-headwindMs],['slope',slope],['factor',factor]];
    for(const [key,value] of stages) {
      const axes=g[key+'X'],reference=key==='mass'?g.refMass:key==='factor'?1.67:0;
      const refX=key==='mass'?g.massCurves[0][0][0]:axisValue(axes,reference),actualX=key==='mass'&&value===g.refMass*1000?refX:axisValue(axes,key==='mass'?value/1000:value);
      if(refX==null||actualX==null)return null;
      y=transferY(y,g[key+'Curves'],g[key+'Curves'].map((_,i)=>i),refX,actualX);
      if(y==null)return null;
    }
    let distance=inverseAxis(g.y,y);const k=frictionFactor(AFM.frictionLanding,friction==null?.6:friction);
    return distance==null||k==null?null:{distance:distance*k,dryDistance:distance,frictionFactor:k};
  }
  function windComponents(windFromTrue,runwayTrue,speedKt) {
    const angle=(windFromTrue-runwayTrue)*Math.PI/180;
    return {headwindKt:speedKt*Math.cos(angle),crosswindKt:speedKt*Math.sin(angle)};
  }
  function bearing(lat1,lon1,lat2,lon2) {
    const r=Math.PI/180,p1=lat1*r,p2=lat2*r,dl=(lon2-lon1)*r;
    return (Math.atan2(Math.sin(dl)*Math.cos(p2),Math.cos(p1)*Math.sin(p2)-Math.sin(p1)*Math.cos(p2)*Math.cos(dl))/r+360)%360;
  }
  function pressureAltitude(elevationFt,qnh) {
    return elevationFt+145366.45*(1-Math.pow(qnh/1013.25,.190284));
  }
  function approachSpeed(mass,flaps,headwindKt,automatic,turbulence) {
    const reference=vref(mass,flaps);if(reference==null)return null;
    const wind=headwindKt>10?Math.min(15,.3*headwindKt):0,increment=automatic||turbulence?5:0;
    return {vref:reference,windCorrection:wind,referenceCorrection:increment,vapp:rounded(reference+wind+increment)};
  }
  function takeoffPerformance(input) {
    const corrected=correctedTakeoff(input),balanced=balancedField(input.flaps,corrected);
    const required=requiredTakeoff(input.flaps,input.mass,input.oat,input.pressureAltitude);
    const base=takeoff(input.mass,input.flaps,input.cg,balanced?balanced.ratio:null);
    const speeds=base?{...base,v1:balanced?base.v1:null}:null;
    return {corrected,balanced,required,speeds,margin:balanced&&required!=null?balanced.distance-required:null};
  }
  function landingPerformance(input) {
    const required=requiredLanding(input.flaps,input.mass,input.oat,input.pressureAltitude,input.headwindMs,input.slope,input.factor,input.friction);
    return {required,approach:approachSpeed(input.mass,input.flaps,input.headwindKt,input.automatic,input.turbulence),margin:required&&Number.isFinite(input.lda)?input.lda-required.distance:null};
  }
  const api={CG,TRIM_MASS,TRIM,VREF_MASS,VREF,FWD_CG,AFT_CG,ZFW_AFT_CG,bracket,trim,takeoff,vref,interpolate,masses,fmt,clamp,axisValue,inverseAxis,xAtY,yAtX,familyAtX,transferY,transferStageX,frictionFactor,correctedTakeoff,balancedField,requiredTakeoff,requiredLanding,windComponents,bearing,pressureAltitude,approachSpeed,takeoffPerformance,landingPerformance};
  if (typeof module!=='undefined' && module.exports) module.exports=api;
  root.EFBLogic=api;
})(typeof window!=='undefined'?window:globalThis);
