// iLabs SSJ native X-Plane 12 browser-window EFB.
// The browser owns layout and input; this bridge exposes only whitelisted aircraft data.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
#include <windows.h>

#include "XPLMPlugin.h"
#include "XPLMMenus.h"
#include "XPLMUtilities.h"
#include "XPLMDataAccess.h"
#include "XPLMDisplay.h"
#include "XPLMScenery.h"
#include "XPLMGraphics.h"

PLUGIN_API int XPluginStart(char *outName,char *outSig,char *outDesc);

#define WINDOW_W 1280
#define WINDOW_H 860
#define JSON_CAP 6

typedef struct {
    const char *key;
    const char *path;
    float min_value;
    float max_value;
    int writable;
    XPLMDataRef ref;
} Binding;

enum {
    B_GS, B_LAT, B_LON, B_HDG, B_ALT, B_FUEL, B_GW, B_EMPTY, B_ZULU,
    B_ONGROUND, B_PARKING, B_LOAD, B_LOADMSG,
    B_PAX, B_CARGO, B_DISTANCE, B_ALTERNATE, B_RESERVE, B_TAXI, B_APU,
    B_NF, B_TF, B_CF, B_PF, B_PW, B_CW, B_TW,
    B_ZFWCG, B_TOWCG, B_LDWCG, B_CGFWD, B_CGAFT, B_CGMET, B_TARGETCG,
    B_GPU1, B_GPU2, B_DOORL, B_DOORR, B_HOLDFWD, B_HOLDAFT, B_ICE,
    B_COUNT
};

static Binding g_b[B_COUNT] = {
    {"gs","sim/flightmodel/position/groundspeed",0,0,0,NULL},
    {"lat","sim/flightmodel/position/latitude",0,0,0,NULL},
    {"lon","sim/flightmodel/position/longitude",0,0,0,NULL},
    {"hdg","sim/flightmodel/position/true_psi",0,0,0,NULL},
    {"alt","sim/cockpit2/gauges/indicators/altitude_ft_pilot",0,0,0,NULL},
    {"fuel","sim/flightmodel/weight/m_fuel_total",0,0,0,NULL},
    {"gw","sim/flightmodel/weight/m_total",0,0,0,NULL},
    {"emptyWeight","sim/aircraft/weight/acf_m_empty",0,0,0,NULL},
    {"zulu","sim/time/zulu_time_sec",0,0,0,NULL},
    {"onGround","sim/flightmodel/failures/onground_any",0,0,0,NULL},
    {"parking","sim/cockpit2/controls/parking_brake_ratio",0,0,0,NULL},
    {"load","WF/LOAD",0,0,0,NULL},
    {"loadMsg","WF/loadMsg",0,0,0,NULL},
    {"NumPas","screens/NumPas",0,108,1,NULL},
    {"CargoWT","screens/CargoWT",0,4200,1,NULL},
    {"Distance","screens/Distance",0,6000,1,NULL},
    {"Alternative","screens/Alternative",0,2000,1,NULL},
    {"Contingiency","screens/Contingiency",0,10,1,NULL},
    {"Taxi","screens/Taxi",0,60,1,NULL},
    {"Apu","screens/Apu",0,60,1,NULL},
    {"NF","WF/NF",0,0,0,NULL},
    {"TF","WF/TF",0,0,0,NULL},
    {"CF","WF/CF",0,0,0,NULL},
    {"PF","WF/PF",0,0,0,NULL},
    {"PW","WF/PW",0,0,0,NULL},
    {"CW","WF/CW",0,0,0,NULL},
    {"TW","WF/TW",0,0,0,NULL},
    {"zfwCG","WF/zfwCG",0,0,0,NULL},
    {"towCG","WF/towCG",0,0,0,NULL},
    {"landingCG","WF/landingCG",0,0,0,NULL},
    {"cgFwd","WF/cgFwd",0,0,0,NULL},
    {"cgAft","WF/cgAft",0,0,0,NULL},
    {"cgTargetMet","WF/cgTargetMet",0,0,0,NULL},
    {"targetCG","WF/targetCG",-1,36,1,NULL},
    {"gpu1","elec/gpu1",0,1,1,NULL},
    {"gpu2","elec/gpu2",0,1,1,NULL},
    {"doorL","sim/cockpit2/switches/custom_slider_on[0]",0,1,1,NULL},
    {"doorR","sim/cockpit2/switches/custom_slider_on[1]",0,1,1,NULL},
    {"cargoFwd","sim/cockpit2/switches/custom_slider_on[10]",0,1,1,NULL},
    {"cargoAft","sim/cockpit2/switches/custom_slider_on[11]",0,1,1,NULL},
    {"ice","prep/ice",0,1,1,NULL}
};

static XPLMWindowID g_window = NULL;
static XPLMCommandRef g_toggle_command = NULL;
static int g_menu_item = -1;
static char g_root[MAX_PATH] = {0};

static void log_message(const char *message)
{
    XPLMDebugString("iLabs SSJ: ");
    XPLMDebugString(message);
    XPLMDebugString("\n");
}

static void ensure_refs(void)
{
    int i;
    for (i=0;i<B_COUNT;i++) {
        if (!g_b[i].ref) g_b[i].ref=XPLMFindDataRef(g_b[i].path);
    }
}

static float value(int index)
{
    if (!g_b[index].ref) return 0.0f;
    /* onground_any is an integer dataref. XPLMGetDataf does not perform
       an int-to-float conversion and can therefore report zero on the ground. */
    if (index==B_ONGROUND) return (float)XPLMGetDatai(g_b[index].ref);
    return XPLMGetDataf(g_b[index].ref);
}

static int safe_ground(void)
{
    return value(B_ONGROUND)==1.0f && value(B_PARKING)>0.5f;
}

static int json_string(const char *json,const char *key,char *out,size_t out_size)
{
    char needle[80];
    const char *p,*end;
    size_t n=0;
    snprintf(needle,sizeof(needle),"\"%s\"",key);
    p=strstr(json,needle);
    if (!p) return 0;
    p=strchr(p+strlen(needle),':');
    if (!p) return 0;
    p++;
    while (*p && isspace((unsigned char)*p)) p++;
    if (*p!='\"') return 0;
    p++;
    while (*p && *p!='\"' && n+1<out_size) {
        if (*p=='\\' && p[1]) p++;
        out[n++]=*p++;
    }
    out[n]='\0';
    end=strchr(p,'\"');
    return end!=NULL;
}

static int json_number(const char *json,const char *key,double *out)
{
    char needle[80];
    const char *p;
    char *end;
    snprintf(needle,sizeof(needle),"\"%s\"",key);
    p=strstr(json,needle);
    if (!p) return 0;
    p=strchr(p+strlen(needle),':');
    if (!p) return 0;
    p++;
    while (*p && isspace((unsigned char)*p)) p++;
    *out=strtod(p,&end);
    return end!=p;
}

static char *escape_json(const char *text,size_t length)
{
    size_t i,pos=0;
    char *out=(char *)malloc(length*JSON_CAP+1);
    if (!out) return NULL;
    for (i=0;i<length;i++) {
        unsigned char c=(unsigned char)text[i];
        switch (c) {
            case '\"': out[pos++]='\\';out[pos++]='\"';break;
            case '\\': out[pos++]='\\';out[pos++]='\\';break;
            case '\b': out[pos++]='\\';out[pos++]='b';break;
            case '\f': out[pos++]='\\';out[pos++]='f';break;
            case '\n': out[pos++]='\\';out[pos++]='n';break;
            case '\r': out[pos++]='\\';out[pos++]='r';break;
            case '\t': out[pos++]='\\';out[pos++]='t';break;
            default:
                if (c<32) sprintf(out+pos,"\\u%04x",c),pos+=6;
                else out[pos++]=(char)c;
        }
    }
    out[pos]='\0';
    return out;
}

static const char *browser_state(XPLMWindowID window,const char *json,void *refcon)
{
    static char out[32768];
    size_t used;
    int i;
    (void)window;(void)json;(void)refcon;
    ensure_refs();
    used=(size_t)snprintf(out,sizeof(out),"{\"ok\":true,\"native\":true,\"ready\":%s",g_b[B_PAX].ref?"true":"false");
    for (i=0;i<B_COUNT && used<sizeof(out)-256;i++) {
        if (i==B_LOADMSG) continue;
        used+=(size_t)snprintf(out+used,sizeof(out)-used,",\"%s\":%.4f",g_b[i].key,value(i));
    }
    if (g_b[B_LOADMSG].ref && used<sizeof(out)-1024) {
        char raw[129],*escaped;
        int count=XPLMGetDatab(g_b[B_LOADMSG].ref,raw,0,128);
        if (count<0) count=0;
        raw[count]='\0';
        escaped=escape_json(raw,(size_t)count);
        if (escaped) {
            used+=(size_t)snprintf(out+used,sizeof(out)-used,",\"loadMsg\":\"%s\"",escaped);
            free(escaped);
        }
    }
    snprintf(out+used,sizeof(out)-used,"}");
    return XPLMReturnString(out);
}

static const char *browser_set(XPLMWindowID window,const char *json,void *refcon)
{
    char name[64];
    double number;
    int i;
    (void)window;(void)refcon;
    ensure_refs();
    if (!json_string(json,"name",name,sizeof(name)) || !json_number(json,"value",&number))
        return XPLMReturnString("{\"ok\":false,\"error\":\"bad arguments\"}");
    if (!safe_ground())
        return XPLMReturnString("{\"ok\":false,\"error\":\"ON GROUND / SET PARKING BRAKE\"}");
    for (i=0;i<B_COUNT;i++) {
        if (g_b[i].writable && strcmp(name,g_b[i].key)==0 && g_b[i].ref) {
            float v=(float)number;
            if (v<g_b[i].min_value) v=g_b[i].min_value;
            if (v>g_b[i].max_value) v=g_b[i].max_value;
            if (i==B_TARGETCG && number<0) v=-1.0f;
            XPLMSetDataf(g_b[i].ref,v);
            return XPLMReturnString("{\"ok\":true}");
        }
    }
    return XPLMReturnString("{\"ok\":false,\"error\":\"dataref not allowed\"}");
}

static const char *browser_command(XPLMWindowID window,const char *json,void *refcon)
{
    char name[32];
    XPLMCommandRef command=NULL;
    (void)window;(void)refcon;
    if (!json_string(json,"name",name,sizeof(name)))
        return XPLMReturnString("{\"ok\":false}");
    if (strcmp(name,"close")==0) {
        if (g_window) XPLMSetWindowIsVisible(g_window,0);
        return XPLMReturnString("{\"ok\":true}");
    }
    if (!safe_ground()) return XPLMReturnString("{\"ok\":false,\"error\":\"GROUND INTERLOCK\"}");
    if (strcmp(name,"CANCEL_LOAD")==0) {
        ensure_refs();
        if (!g_b[B_LOAD].ref) return XPLMReturnString("{\"ok\":false,\"error\":\"load dataref not available\"}");
        XPLMSetDataf(g_b[B_LOAD].ref,0.0f);
        return XPLMReturnString("{\"ok\":true}");
    }
    if (strcmp(name,"LOAD")==0) command=XPLMFindCommand("LOAD");
    else if (strcmp(name,"COMP3")==0) command=XPLMFindCommand("COMP3");
    if (command) {
        XPLMCommandOnce(command);
        return XPLMReturnString("{\"ok\":true}");
    }
    return XPLMReturnString("{\"ok\":false,\"error\":\"command not available\"}");
}

static int init_paths(void)
{
    HMODULE module=NULL;
    char *slash;
    int i;
    if (!GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
            (LPCSTR)&XPluginStart,&module)) return 0;
    if (!GetModuleFileNameA(module,g_root,(DWORD)sizeof(g_root))) return 0;
    for (i=0;i<4;i++) {
        slash=strrchr(g_root,'\\');
        if (!slash) return 0;
        *slash='\0';
    }
    return 1;
}

static const char *browser_read(XPLMWindowID window,const char *json,void *refcon)
{
    char name[24],id[16],path[MAX_PATH*2];
    FILE *file;
    long size;
    char *raw,*escaped,*response;
    size_t raw_size;
    (void)window;(void)refcon;
    if (!g_root[0] || !json_string(json,"name",name,sizeof(name)))
        return XPLMReturnString("{\"ok\":false}");
    if (strcmp(name,"ofp")==0) snprintf(path,sizeof(path),"%s\\Custom Avionics\\efb_data\\ofp.txt",g_root);
    else if (strcmp(name,"airports")==0) snprintf(path,sizeof(path),"%s\\Custom Avionics\\efb_data\\airports.txt",g_root);
    else if (strcmp(name,"airport")==0 && json_string(json,"id",id,sizeof(id))) {
        size_t i,n=strlen(id);
        if (n==0 || n>8) return XPLMReturnString("{\"ok\":false}");
        for (i=0;i<n;i++) if (!isalnum((unsigned char)id[i])) return XPLMReturnString("{\"ok\":false}");
        snprintf(path,sizeof(path),"%s\\Custom Avionics\\efb_data\\airports\\%s.txt",g_root,id);
    } else return XPLMReturnString("{\"ok\":false}");
    file=fopen(path,"rb");
    if (!file) return XPLMReturnString("{\"ok\":false,\"error\":\"file not found\"}");
    fseek(file,0,SEEK_END);size=ftell(file);fseek(file,0,SEEK_SET);
    if (size<0 || size>16000000) {fclose(file);return XPLMReturnString("{\"ok\":false,\"error\":\"file too large\"}");}
    raw_size=(size_t)size;
    raw=(char *)malloc(raw_size+1);
    if (!raw) {fclose(file);return XPLMReturnString("{\"ok\":false}");}
    if (raw_size && fread(raw,1,raw_size,file)!=raw_size) {free(raw);fclose(file);return XPLMReturnString("{\"ok\":false}");}
    fclose(file);raw[raw_size]='\0';
    escaped=escape_json(raw,raw_size);free(raw);
    if (!escaped) return XPLMReturnString("{\"ok\":false}");
    response=(char *)malloc(strlen(escaped)+32);
    if (response) sprintf(response,"{\"ok\":true,\"text\":\"%s\"}",escaped);
    free(escaped);
    if (!response) return XPLMReturnString("{\"ok\":false}");
    {
        const char *result=XPLMReturnString(response);
        free(response);
        return result;
    }
}

static const char *browser_probe_terrain(XPLMWindowID window,const char *json,void *refcon)
{
    static char out[320];
    double lat,lon,x,y,z,magvar,dlat,dlon;
    XPLMProbeRef probe;
    XPLMProbeInfo_t info;
    XPLMProbeResult result;
    (void)window;(void)refcon;
    if(!json_number(json,"lat",&lat)||!json_number(json,"lon",&lon)||
            lat<-90.0||lat>90.0||lon<-180.0||lon>180.0)
        return XPLMReturnString("{\"ok\":false,\"error\":\"bad coordinates\"}");
    magvar=XPLMGetMagneticVariation(lat,lon);
    ensure_refs();
    dlat=lat-value(B_LAT);
    dlon=(lon-value(B_LON))*cos(lat*3.14159265358979323846/180.0);
    /* Terrain probes are meaningful only for scenery loaded around the aircraft. */
    if(fabs(dlat)>.75||fabs(dlon)>.75) {
        snprintf(out,sizeof(out),"{\"ok\":false,\"error\":\"airport is outside loaded scenery\",\"magneticVariation\":%.4f}",magvar);
        return XPLMReturnString(out);
    }
    probe=XPLMCreateProbe(xplm_ProbeY);
    if(!probe)return XPLMReturnString("{\"ok\":false,\"error\":\"terrain probe unavailable\"}");
    XPLMWorldToLocal(lat,lon,0.0,&x,&y,&z);
    memset(&info,0,sizeof(info));info.structSize=sizeof(info);
    result=XPLMProbeTerrainXYZ(probe,(float)x,(float)y+50000.0f,(float)z,&info);
    XPLMDestroyProbe(probe);
    if(result!=xplm_ProbeHitTerrain||!isfinite(info.locationY)||info.locationY<-500.0f||info.locationY>10000.0f)
        return XPLMReturnString("{\"ok\":false,\"error\":\"terrain is not loaded\"}");
    snprintf(out,sizeof(out),"{\"ok\":true,\"elevationFt\":%.3f,\"magneticVariation\":%.4f}",info.locationY*3.280839895,magvar);
    return XPLMReturnString(out);
}

static int toggle_handler(XPLMCommandRef command,XPLMCommandPhase phase,void *refcon)
{
    (void)command;(void)refcon;
    if (phase==xplm_CommandBegin && g_window) {
        int visible=!XPLMGetWindowIsVisible(g_window);
        XPLMSetWindowIsVisible(g_window,visible);
        if (visible) XPLMBringWindowToFront(g_window);
    }
    return 1;
}

static void load_error(XPLMWindowID window,const char *url,const char *error,void *refcon)
{
    (void)window;(void)url;(void)refcon;
    log_message(error);
}

static int create_native_window(void)
{
    XPLMCreateWindow_t params;
    int l,t,r,b,w,h;
    char raw[MAX_PATH*2],url[MAX_PATH*4+32],*src,*dst;
    if (g_window || !init_paths()) return g_window!=NULL;
    XPLMGetScreenBoundsGlobal(&l,&t,&r,&b);
    w=r-l-100;if (w>WINDOW_W) w=WINDOW_W;if (w<900) w=900;
    h=t-b-100;if (h>WINDOW_H) h=WINDOW_H;if (h<650) h=650;
    memset(&params,0,sizeof(params));
    params.structSize=sizeof(params);
    params.left=l+(r-l-w)/2;params.right=params.left+w;
    params.top=t-(t-b-h)/2;params.bottom=params.top-h;
    params.visible=0;
    params.decorateAsFloatingWindow=xplm_WindowDecorationRoundRectangle;
    params.layer=xplm_WindowLayerFloatingWindows;
    params.contentType=xplm_WindowContentTypeBrowser;
    params.browserLoadErrorFunc=load_error;
    g_window=XPLMCreateWindowEx(&params);
    if (!g_window) {log_message("XPLM browser windows require a current X-Plane 12 build.");return 0;}
    XPLMWindowAddBrowserFunction(g_window,"getState",browser_state,NULL);
    XPLMWindowAddBrowserFunction(g_window,"setData",browser_set,NULL);
    XPLMWindowAddBrowserFunction(g_window,"command",browser_command,NULL);
    XPLMWindowAddBrowserFunction(g_window,"readData",browser_read,NULL);
    XPLMWindowAddBrowserFunction(g_window,"probeTerrain",browser_probe_terrain,NULL);
    XPLMSetWindowTitle(g_window,"iLabs SSJ");
    snprintf(raw,sizeof(raw),"file:///%s/plugins/SSJ100-95/ui/index.html",g_root);
    for (src=raw,dst=url;*src;src++,dst++) {
        if (*src=='\\') *dst='/';
        else if (*src==' ') {memcpy(dst,"%20",3);dst+=2;}
        else *dst=*src;
    }
    *dst='\0';
    XPLMWindowSetURL(g_window,url);
    XPLMSetWindowPositioningMode(g_window,xplm_WindowPopOut,-1);
    /* Pop-out setup can reveal a browser window: startup must remain hidden. */
    XPLMSetWindowIsVisible(g_window,0);
    return 1;
}

PLUGIN_API int XPluginStart(char *outName,char *outSig,char *outDesc)
{
    strcpy(outName,"SSJ100-95");
    strcpy(outSig,"ilabs.ssj100.native.efb");
    strcpy(outDesc,"Native separate-window EFB for the iLabs SSJ100-95.");
    return 1;
}

PLUGIN_API void XPluginStop(void)
{
    if (g_menu_item>=0) XPLMRemoveMenuItem(XPLMFindPluginsMenu(),g_menu_item);
    if (g_window) XPLMDestroyWindow(g_window);
    g_window=NULL;g_menu_item=-1;g_toggle_command=NULL;
}

PLUGIN_API int XPluginEnable(void)
{
    g_toggle_command=XPLMCreateCommand("SSJ100_EFB_TOGGLE","Show or hide the iLabs SSJ EFB window");
    if (!g_toggle_command || !create_native_window()) return 0;
    XPLMRegisterCommandHandler(g_toggle_command,toggle_handler,1,NULL);
    g_menu_item=XPLMAppendMenuItemWithCommand(XPLMFindPluginsMenu(),"SSJ100-95",g_toggle_command);
    return g_menu_item>=0;
}

PLUGIN_API void XPluginDisable(void)
{
    if (g_menu_item>=0) XPLMRemoveMenuItem(XPLMFindPluginsMenu(),g_menu_item);
    if (g_toggle_command) XPLMUnregisterCommandHandler(g_toggle_command,toggle_handler,1,NULL);
    if (g_window) XPLMDestroyWindow(g_window);
    g_window=NULL;g_menu_item=-1;g_toggle_command=NULL;
}

PLUGIN_API void XPluginReceiveMessage(XPLMPluginID from,long msg,void *param)
{
    (void)from;(void)msg;(void)param;
}
