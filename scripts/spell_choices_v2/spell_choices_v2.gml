/// Independent reproducible RNG; particle/audio randomness cannot change a prepared offer sequence.
function spell_choice_random(_limit) {
    global.choice_rng=(global.choice_rng*16807) mod 2147483647;
    return floor(global.choice_rng/2147483647*max(1,_limit));
}
function spell_choices_v2(_source) {
    if(_source=="start")return;
    var upgrades=[],fresh=[],catalog=spell_catalog();
    for(var i=0;i<array_length(catalog);i++) {
        var d=catalog[i];if(!d.implemented || !spell_in_pool(d))continue;
        // K54: the pool holds the neutral forms; a form that took an element may be its Fassung now (Feuerball for
        // Geschoss): the upgrade is offered for what the entry is
        var e=fm_entry_of_form(d.id),sid=is_struct(e) ? e.id : d.id;
        var lv=is_struct(e) ? e.level : 0,list=d.type==SPELL_TYPE.ACTIVE ? global.active_spells : global.passive_spells;
        if(lv>=9 || (lv==0 && array_length(list)>=spell_slot_limit(d.type==SPELL_TYPE.ACTIVE)))continue;
        var option={id:sid,name:spell_title(sid),type:d.type==1 ? "active" : "passive",level:lv};
        if(spell_variant_rank(lv+1) && is_array(spell_variant_defs(sid)))option.variants=spell_variant_options(sid,lv+1,option.type); // choice rank (02.12.2026)
        if(lv>0)array_push(upgrades,option);else array_push(fresh,option);
    }
    upgrades=array_concat(upgrades,fmc_fusion_offers()); // the next rank of a fusion counts as an upgrade (K72, scripts/form_choices)
    var options=[];
    // First level-ups (user order 01.12.2026): two of the three cards are new abilities while places are free, so the
    // six places fill within about two minutes; the third card stays an upgrade when one exists.
    if(_source=="levelup" && global.current_level<=progression_config().early_offers+1)
        repeat(2)if(array_length(fresh)>0){var n=spell_choice_random(array_length(fresh));array_push(options,fresh[n]);array_delete(fresh,n,1);}
    // One owned upgrade and one new option when both exist; the third favours investment 65/35.
    if(array_length(upgrades)>0){var n=spell_choice_random(array_length(upgrades));array_push(options,upgrades[n]);array_delete(upgrades,n,1);}
    if(array_length(fresh)>0 && array_length(options)<3){var n=spell_choice_random(array_length(fresh));array_push(options,fresh[n]);array_delete(fresh,n,1);}
    while(array_length(options)<3 && array_length(upgrades)+array_length(fresh)>0) {
        var use_upgrade=array_length(upgrades)>0 && (array_length(fresh)==0 || spell_choice_random(100)<65);
        var pool=use_upgrade ? upgrades : fresh,n=spell_choice_random(array_length(pool));array_push(options,pool[n]);
        if(use_upgrade)array_delete(upgrades,n,1);else array_delete(fresh,n,1);
    }
    // reactions (02.12.2026): a possible fusion always takes a card (K58: back as before K54); a gift ("Gabe") is rare:
    // one in eight level-ups and at most one per run (03.12.2026; one in three and any number before)
    var rxo=rx_offers(),fus=[],duo=[];for(var i=0;i<array_length(rxo);i++)if(rxo[i].type=="fusion")array_push(fus,rxo[i]);else array_push(duo,rxo[i]);
    if(array_length(fus)>0){var pick=fus[spell_choice_random(array_length(fus))];if(array_length(options)>=3)options[2]=pick;else array_push(options,pick);}
    else if(array_length(duo)>0 && spell_choice_random(8)==0){var pick=duo[spell_choice_random(array_length(duo))];if(array_length(options)>=3)options[2]=pick;else array_push(options,pick);}
    // An empty active build always has at least one actual attack to choose from.
    if(array_length(global.active_spells)==0 && array_length(options)>0) {
        var has_active=false;for(var i=0;i<array_length(options);i++)if(options[i].type=="active")has_active=true;
        if(!has_active)for(var i=0;i<array_length(catalog);i++)if(catalog[i].type==1 && catalog[i].implemented && spell_in_pool(catalog[i])){options[array_length(options)-1]={id:catalog[i].id,name:spell_title(catalog[i].id),type:"active",level:0};break;}
    }
    // Deterministic shuffle prevents a fixed card position for upgrades.
    for(var i=array_length(options)-1;i>0;i--){var j=spell_choice_random(i+1),temp=options[i];options[i]=options[j];options[j]=temp;}
    // complete build (every ability on rank 9): the information card
    if(array_length(options)==0)options=[{id:-1,name:"Build vollstaendig",type:"info",level:9}];
    global.spell_options=options;global.selected_spell_index=0;global.choice_open=false;global.choice_mouse_armed=false;
    global.levelup_active=_source=="levelup";global.chest_collected=_source=="chest";global.game_paused=true;
}
function spell_type_color(_sid) {var d=GetSpellData(_sid);return is_struct(d) && d.type==2 ? make_color_rgb(191,132,242) : make_color_rgb(87,211,242);}
function spell_choice_badge(_option) {if(_option.type=="fusion")return "FUSION";if(_option.type=="fusionrank")return variable_struct_exists(_option,"variant") ? "WAHL" : (variable_struct_exists(_option,"variants") ? "WAHLRANG" : "FUSION");if(_option.type=="duo")return "GABE";return _option.type=="info" ? "MAXIMUM" : (variable_struct_exists(_option,"variant") ? "WAHL" : (variable_struct_exists(_option,"variants") ? "WAHLRANG" : (_option.level>0 ? "UPGRADE" : "NEU")));}
