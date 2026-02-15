.imm.slotNames:("****";enlist",")0:`$":",.imm.dataPath,"/slotnames.csv";
.imm.legItemPage:{[row]
    r:();
    slotNames:select from .imm.slotNames where slotname~\:row`essSlot;
    slotName:first slotNames;
    r,:enlist"";
    r,:enlist"======PAGE: ",row[`essName],"======";
    r,:enlist"{{DILegItemHeader|",row[`class],"|",slotName[`nameTop],"|",row[`skill],"}}";
    r,:enlist"==Stats==";
    r,:enlist"{{DILegendStat}}";
    r,:enlist"*'''Legendary'''<br/>",row[`essDescr];
    r,:enlist"{{C|Legendary ",row[`class]," ",slotName[`nameBottom]," (Diablo Immortal)}}";
    r};
.imm.procLegendaryItems:{
    skills:("***";enlist",")0:`$":",.imm.dataPath,"/skills.csv";
    skill2class:(exec skill!class from skills),exec alias!class from select from skills where 0<count each alias;
    class2skills:group skill2class;
    unalias:(exec skill!skill from skills),exec alias!skill from skills where 0<count each alias;
    src:read0`$":",.imm.dataPath,"/leg_item_input.txt";
    src[1]
    src:ssr/[;("’";"\342\200\257");"' "]each src except enlist"";
    cls:7 cut src;
    clsname:cls[;0];
    ess:trim 1_/:cls;
    essName:first each/:" ("vs/:/:first each/:": "vs/:/:ess;
    essDescr:last each/:": "vs/:/:ess;
    essSlot:-1_/:/:last each/:" ("vs/:/:first each/:": "vs/:/:ess;
    items:update class:clsname j from ungroup([]j:til count cls;essName;essDescr;essSlot);
    items:update skill:unalias{y first where{x=min x}first each x ss/:y except enlist""}'[essDescr;class2skills class]from items;
    updInfo:();
    updInfo,:enlist"======UPDATE INFO======";
    updInfo,:{"**'''[[",x[`class],"]]''': ",", "sv "[[",/:x[`essName],\:"]]"}each 0!select essName by class from items;
    updInfo,:raze .imm.legItemPage each items;
    (`$":",.imm.dataPath,"/leg_item_output.txt")0:updInfo};

/
.imm.procLegendaryItems[]