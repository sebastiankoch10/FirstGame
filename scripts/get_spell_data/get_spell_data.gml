/// Runtime data and previews resolve the same central catalog.
function GetSpellData(_id,_level=undefined) {
 if(is_string(_id)){var sid=name_to_spell_id(_id);return is_undefined(sid) ? undefined : spell_values(sid,is_undefined(_level) ? 1 : _level);}
 // id -> place in the catalog, built once (02.12.2026: new abilities 119-124 and 307-312 made the fixed offsets wrong;
 // 12.12.2026: the own abilities of the forms have ids 600-799, K62)
 static where=undefined;var data=spell_catalog();
 if(is_undefined(where)){where=array_create(1024,-1);for(var i=0;i<array_length(data);i++)if(data[i].id>=0 && data[i].id<1024)where[data[i].id]=i;}
 if(!is_numeric(_id) || _id<0 || _id>=1024)return undefined;
 var at=where[_id];return at>=0 ? data[at] : undefined;
}
