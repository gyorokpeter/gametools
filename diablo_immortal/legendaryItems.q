.imm.init:{
    .imm.slotNames:("****";enlist",")0:`$":",.imm.dataPath,"/slotnames.csv";
    .imm.skills:("***";enlist",")0:`$":",.imm.dataPath,"/skills.csv";
    .imm.skill2class:(exec skill!class from .imm.skills),exec alias!class from select from .imm.skills where 0<count each alias;
    .imm.class2skills:group .imm.skill2class;
    .imm.unalias:(exec skill!skill from .imm.skills),exec alias!skill from .imm.skills where 0<count each alias;
    };
.imm.init[];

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
.imm.procLegendaryItemsSrcCommon:{[clsname;ess]
    essName:first each/:" ("vs/:/:first each/:": "vs/:/:ess;
    essDescr:last each/:": "vs/:/:ess;
    essSlot:-1_/:/:last each/:" ("vs/:/:first each/:": "vs/:/:ess;
    items:update class:clsname j from ungroup([]j:til count cls;essName;essDescr;essSlot);
    items:update skill:.imm.unalias{y first where{x=min x}first each x ss/:y except enlist""}'[essDescr;.imm.class2skills class]from items;
    `class xasc items};
.imm.procLegendaryItemsSrc:()!();
.imm.procLegendaryItemsSrc[2026.04.28]:{[src]
    //Wizard
    //Foo (main hand): Bar
    cls:7 cut src;
    clsname:cls[;0];
    ess:trim 1_/:cls;
    .imm.procLegendaryItemsSrcCommon[clsname;ess]};
.imm.procLegendaryItemsSrc[2026.04.29]:{[src]
    //Wizard
    //Foo (main hand)
    //    Bar
    cls:13 cut src;
    clsname:cls[;0];
    ess:" "sv/:/:2 cut/:trim 1_/:cls;
    .imm.procLegendaryItemsSrcCommon[clsname;ess]};
.imm.procLegendaryItems:{[ver]
    //ver:2026.04.29
    if[type[ver]<>neg type key .imm.procLegendaryItemsSrc;'"bad ver"];
    if[not ver in key .imm.procLegendaryItemsSrc;'"bad ver"];
    src:read0`$":",.imm.dataPath,"/leg_item_input.txt";
    src:ssr/[;("’";"\342\200\257");"' "]each src except enlist"";
    items:.imm.procLegendaryItemsSrc[ver][src];
    updInfo:();
    updInfo,:enlist"======UPDATE INFO======";
    updInfo,:{"**'''[[",x[`class],"]]''': ",", "sv "[[",/:x[`essName],\:"]]"}each 0!select essName by class from items;
    updInfo,:raze .imm.legItemPage each items;
    (`$":",.imm.dataPath,"/leg_item_output.txt")0:updInfo};

/
.imm.procLegendaryItems 2026.04.29