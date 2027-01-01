/* Compiler-produced .atto -> linked v1 guest ABI -> real native app runtime
 * -> recording host adapter. Host ABI evidence, NOT OS widgets or device.
 * Build separately with -DAPP_COUNTER, -DAPP_NAVIGATION, -DAPP_VOLUME,
 * -DAPP_THEME, -DAPP_SLIDER, -DAPP_GREETING, -DAPP_FIELD or -DAPP_PRESS and an
 * LLVM guest.o.
 */
#include "attoxp_app.h"
#include "attoxp_guest_abi_v1.h"
#include "attoxp_wire_v1.h"
#include <assert.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#if defined(NDEBUG)
#error "Compiler guest runtime tests require active assertions"
#endif
#if (defined(APP_COUNTER) + defined(APP_NAVIGATION) + defined(APP_VOLUME) + \
     defined(APP_THEME) + defined(APP_SLIDER) + defined(APP_GREETING) + \
     defined(APP_FIELD) + defined(APP_PRESS)) != 1
#error "Choose exactly one real guest fixture"
#endif

typedef struct {
  int live;
  uint32_t kind, parent;
  char text[AXP_UI_MAX_TEXT_BYTES + 1u];
  axp_ui_handle_v1 token;
} recorded_node;
typedef struct {
  recorded_node nodes[AXP_UI_MAX_NODES + 1u];
  int on_ui, posted, commits, quarantined;
  uint64_t last_revision;
} recorder;

static int is_ui(void *ctx) { return ((recorder *)ctx)->on_ui; }
static void post_drain(void *ctx, axp_app *app) {
  (void)app; ((recorder *)ctx)->posted++;
}
static axp_ui_result create_node(void *ctx, uint32_t id, uint32_t kind,
                                 uint32_t parent, const char *text,
                                 const axp_ui_handle_v1 *token) {
  recorder *r=(recorder *)ctx;
  assert(id > 0 && id <= AXP_UI_MAX_NODES && !r->nodes[id].live);
  if (parent) assert(parent < id && r->nodes[parent].live);
  recorded_node *n=&r->nodes[id];
  assert(strlen(text) <= AXP_UI_MAX_TEXT_BYTES);
  n->live=1; n->kind=kind; n->parent=parent;
  strcpy(n->text,text);
  if (kind==AXP_NODE_BUTTON || kind==AXP_NODE_SWITCH || kind==AXP_NODE_SLIDER ||
      kind==AXP_NODE_FIELD) {
    assert(token && token->generation);
    n->token=*token;
  } else assert(!token);
  return AXP_UI_OK;
}
static axp_ui_result set_text(void *ctx, uint32_t id, const char *text) {
  recorder *r=(recorder *)ctx;
  assert(id > 0 && id <= AXP_UI_MAX_NODES && r->nodes[id].live);
  assert(strlen(text) <= AXP_UI_MAX_TEXT_BYTES);
  strcpy(r->nodes[id].text,text);
  return AXP_UI_OK;
}
static axp_ui_result remove_node(void *ctx, uint32_t id) {
  recorder *r=(recorder *)ctx;
  assert(id > 0 && id <= AXP_UI_MAX_NODES && r->nodes[id].live);
  for(uint32_t i=1;i<=AXP_UI_MAX_NODES;i++)
    assert(!(r->nodes[i].live && r->nodes[i].parent==id));
  memset(&r->nodes[id],0,sizeof r->nodes[id]);
  return AXP_UI_OK;
}
static void committed(void *ctx, uint64_t revision) {
  recorder *r=(recorder *)ctx;
  assert(revision > r->last_revision);
  r->commits++;
  r->last_revision=revision;
}
static void quarantined(void *ctx, axp_ui_result why) {
  (void)why; ((recorder *)ctx)->quarantined++;
}

#ifndef APP_SLIDER /* it has no button or switch */
static void press_and_drain(axp_app *app, recorder *r, uint32_t node) {
  assert(r->nodes[node].live);
  assert(r->nodes[node].kind==AXP_NODE_BUTTON || r->nodes[node].kind==AXP_NODE_SWITCH);
  const uint64_t before=axp_app_revision(app);
  assert(axp_app_press(app,r->nodes[node].token)==AXP_UI_QUEUED);
  assert(axp_app_pending_events(app)==1);
  assert(axp_app_drain(app)==AXP_UI_OK);
  assert(axp_app_pending_events(app)==0);
  assert(axp_app_revision(app)==before+1);
  assert(!r->quarantined);
}
#endif

int main(void) {
  recorder r={0};
  r.on_ui=1;
  const axp_adapter_v1 adapter={
    sizeof adapter,0,&r,is_ui,post_drain,create_node,set_text,
    remove_node,committed,quarantined
  };
  axp_app *app=NULL;
  assert(axp_app_create(axp_guest_linked(),&adapter,&app)==AXP_UI_OK);
  assert(app);
  assert(axp_app_start(app)==AXP_UI_OK);
#ifdef APP_VOLUME
  assert(axp_app_state(app)==30);
#elif defined(APP_SLIDER)
  assert(axp_app_state(app)==20);
#elif defined(APP_GREETING)
  assert(axp_app_state(app)==-1);
#else
  assert(axp_app_state(app)==0);
#endif
  assert(axp_app_revision(app)==1 && r.commits==1);
  assert(!r.quarantined);

#ifdef APP_COUNTER
  assert(!strcmp(r.nodes[2].text,"AttoXP Counter"));
  assert(!strcmp(r.nodes[3].text,"Count: 0"));
  press_and_drain(app,&r,6); /* + */
  assert(axp_app_state(app)==1 && !strcmp(r.nodes[3].text,"Count: 1"));
  press_and_drain(app,&r,5); /* minus */
  assert(axp_app_state(app)==0 && !strcmp(r.nodes[3].text,"Count: 0"));
  press_and_drain(app,&r,5);
  assert(axp_app_state(app)==-1 && !strcmp(r.nodes[3].text,"Count: -1"));
  press_and_drain(app,&r,7); /* reset */
  assert(axp_app_state(app)==0 && !strcmp(r.nodes[3].text,"Count: 0"));
  const axp_ui_handle_v1 stale=r.nodes[6].token;
#elif defined(APP_VOLUME)
  const axp_ui_handle_v1 stale=r.nodes[3].token;
  assert(r.nodes[3].kind==AXP_NODE_SLIDER && !strcmp(r.nodes[3].text,"30 0 100"));
  static const int64_t picks[]={75,100,0,1};
  for (size_t i=0;i<sizeof picks/sizeof picks[0];++i) {
    char want[32];
    assert(axp_app_press_slider(app,stale,picks[i])==AXP_UI_QUEUED);
    assert(axp_app_drain(app)==AXP_UI_OK && axp_app_state(app)==picks[i]);
    snprintf(want,sizeof want,"Volume: %lld",(long long)picks[i]);
    assert(!strcmp(r.nodes[2].text,want));
  }
  assert(axp_app_press_slider(app,stale,101)==AXP_UI_STALE);
  assert(axp_app_press_slider(app,stale,-1)==AXP_UI_STALE);
  assert(axp_app_press(app,stale)==AXP_UI_BAD_ARGUMENT);
  press_and_drain(app,&r,4); /* Mute */
  assert(axp_app_state(app)==0 && !strcmp(r.nodes[3].text,"0 0 100"));
#elif defined(APP_THEME)
  const axp_ui_handle_v1 stale=r.nodes[4].token;
  assert(r.nodes[4].kind==AXP_NODE_SWITCH && !strcmp(r.nodes[4].text,"0"));
  press_and_drain(app,&r,4); /* switch on */
  assert(!strcmp(r.nodes[4].text,"1") && !strcmp(r.nodes[5].text,"Theme: dark"));
  press_and_drain(app,&r,6); /* Lock */
  assert(axp_app_state(app)==3 && !strcmp(r.nodes[6].text,"Unlock"));
  const uint64_t locked_revision=axp_app_revision(app);
  assert(axp_app_press(app,stale)==AXP_UI_QUEUED); /* refused while locked */
  assert(axp_app_drain(app)==AXP_UI_OK && axp_app_state(app)==3);
  assert(axp_app_revision(app)==locked_revision && !strcmp(r.nodes[4].text,"1"));
  press_and_drain(app,&r,6); /* Unlock */
  press_and_drain(app,&r,4); /* switch off */
  assert(axp_app_state(app)==0 && !strcmp(r.nodes[5].text,"Theme: light"));
#elif defined(APP_SLIDER)
  const axp_ui_handle_v1 stale=r.nodes[3].token, big=r.nodes[4].token;
  assert(!strcmp(r.nodes[3].text,"0 -20 80"));
  assert(axp_app_press_slider(app,stale,42)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK && !strcmp(r.nodes[3].text,"42 -20 80"));
  const uint64_t picked_revision=axp_app_revision(app);
  assert(axp_app_press_slider(app,stale,75)==AXP_UI_QUEUED); /* refused above 60 */
  assert(axp_app_drain(app)==AXP_UI_OK && axp_app_revision(app)==picked_revision);
  assert(!strcmp(r.nodes[2].text,"Volume: 42"));
  assert(axp_app_press_slider(app,stale,81)==AXP_UI_STALE);
  /* Neighbouring values above 2^53 stay distinct. */
  for (int64_t v=INT64_C(9007199254740993);v<=INT64_C(9007199254741003);++v) {
    char want[80];
    assert(axp_app_press_slider(app,big,v)==AXP_UI_QUEUED);
    assert(axp_app_drain(app)==AXP_UI_OK);
    snprintf(want,sizeof want,"%lld 9007199254740993 9007199254741003",(long long)v);
    assert(!strcmp(r.nodes[4].text,want));
  }
  assert(axp_app_press_slider(app,big,INT64_C(9007199254741004))==AXP_UI_STALE);
#elif defined(APP_GREETING)
  const axp_ui_handle_v1 stale=r.nodes[2].token;
  assert(r.nodes[2].kind==AXP_NODE_FIELD && !strcmp(r.nodes[2].text,"Your name\n1\n"));
  assert(axp_app_edit(app,stale,1,"B\xC3\xB8",3)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK && !strcmp(r.nodes[3].text,"Hi B\xC3\xB8!"));
  assert(!strcmp(r.nodes[2].text,"Your name\n1\n")); /* typing does not rewrite the field */
  press_and_drain(app,&r,4); /* Clear */
  assert(!strcmp(r.nodes[2].text,"Your name\n2\n") && !strcmp(r.nodes[3].text,"What is your name?"));
  assert(axp_app_edit(app,stale,1,"old",3)==AXP_UI_STALE);
  assert(axp_app_edit(app,stale,2,"Ada",3)==AXP_UI_QUEUED);
  assert(axp_app_press(app,stale)==AXP_UI_QUEUED); /* Enter */
  assert(axp_app_drain(app)==AXP_UI_OK && axp_app_state(app)==-3);
#elif defined(APP_FIELD)
  const axp_ui_handle_v1 stale=r.nodes[3].token;
  assert(axp_app_edit(app,stale,0,"Al",2)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK);
  assert(!strcmp(r.nodes[5].text,"Hi Al!") && !strcmp(r.nodes[6].text,"len=2 sent=0"));
  /* The third byte adds a text before the row, so the field is rebuilt as node 4. */
  assert(axp_app_edit(app,stale,0,"Ada",3)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK && r.nodes[4].kind==AXP_NODE_FIELD);
  assert(!strcmp(r.nodes[4].text,"Your name\n0\nAda"));
  assert(!strcmp(r.nodes[6].text,"Hi Ada!") && !strcmp(r.nodes[7].text,"len=3 sent=0"));
  press_and_drain(app,&r,5); /* Send */
  assert(!strcmp(r.nodes[3].text,"Your name\n1\n") && !strcmp(r.nodes[6].text,"len=0 sent=1"));
#elif defined(APP_PRESS)
  const axp_ui_handle_v1 stale=r.nodes[2].token;
  assert(axp_app_edit(app,stale,0,"hel",3)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK);
  press_and_drain(app,&r,3); /* Count leaves the field alone */
  assert(!strcmp(r.nodes[4].text,"Hi hel!") && !strcmp(r.nodes[5].text,"pressed=1"));
  assert(axp_app_edit(app,stale,0,"hell",4)==AXP_UI_QUEUED);
  assert(axp_app_drain(app)==AXP_UI_OK && !strcmp(r.nodes[4].text,"Hi hell!"));
  assert(!strcmp(r.nodes[2].text,"Your name\n0\n") && axp_app_state(app)==1);
#else
  assert(!strcmp(r.nodes[2].text,"Home"));
  assert(!strcmp(r.nodes[3].text,"Visits: 0"));
  const axp_ui_handle_v1 stale=r.nodes[4].token;
  press_and_drain(app,&r,4); /* Open details */
  assert(axp_app_state(app)==1001);
  assert(!strcmp(r.nodes[2].text,"Details"));
  assert(axp_app_press(app,stale)==AXP_UI_STALE);
  press_and_drain(app,&r,5); /* Back */
  assert(axp_app_state(app)==1);
  assert(!strcmp(r.nodes[3].text,"Visits: 1"));
#endif

  const uint64_t final_trace=axp_app_trace(app);
  assert(final_trace!=0 && !r.quarantined);
  assert(axp_app_close(app)==AXP_UI_OK);
  assert(axp_app_press(app,stale)!=AXP_UI_QUEUED);
  assert(axp_app_pending_events(app)==0);
  axp_app_destroy(app);
  puts("ATTOXP_COMPILER_GUEST_NATIVE_RUNTIME_HOST_PASS");
  return 0;
}
