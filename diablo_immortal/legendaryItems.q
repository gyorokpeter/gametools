os:use`os;

.imm.init:{
    .imm.slotNames:("**";enlist",")0:`$":",.imm.dataPath,"/slotnames.csv";
    .imm.slotNames2:2!("*****";enlist",")0:`$":",.imm.dataPath,"/slotnames2.csv";
    .imm.skills:("***";enlist",")0:`$":",.imm.dataPath,"/skills.csv";
    .imm.skill2class:(exec skill!class from .imm.skills),exec alias!class from select from .imm.skills where 0<count each alias;
    .imm.class2skills:group .imm.skill2class;
    .imm.unalias:(exec skill!skill from .imm.skills),exec alias!skill from .imm.skills where 0<count each alias;
    };
.imm.init[];

.imm.legItemPage:{[row]
    r:();
    slotNames:select from .imm.slotNames where (slotname~\:row`essSlot)or slotnameAlias~\:row`essSlot;
    if[0=count slotNames;{'"unrecognized slot"}];
    enlist[([slotname:slotName])]:slotNames;
    slotDetail:.imm.slotNames2$[(slotName;row`class)in key .imm.slotNames2;(slotName;row`class);(slotName;"")];
    r,:enlist"";
    r,:enlist"======PAGE: ",row[`essName],"======";
    r,:enlist"{{DILegItemHeader|",row[`class],"|",slotDetail[`nameTop],"|",row[`skill],$[count slotDetail`tmplParam4;"|",slotDetail[`tmplParam4],"|gear=1";""],"}}";
    r,:enlist"==Stats==";
    r,:enlist"{{DILegendStat}}";
    r,:enlist"*'''Legendary'''<br/>",row[`essDescr];
    r,:enlist"==History==";
    r,:"Introduced in the {{DIUpdate|",.imm.updateDateUS,"}} update.";
    r,:enlist"{{C|Legendary ",row[`class]," ",slotDetail[`nameBottom]," (Diablo Immortal)}}";
    r};

.imm.procLegendaryItemsSrcCommon:{[clsname;ess]
    essName:first each/:" ("vs/:/:first each/:": "vs/:/:ess;
    essDescr:last each/:": "vs/:/:ess;
    essSlot:-1_/:/:last each/:" ("vs/:/:first each/:": "vs/:/:ess;
    items:update class:clsname j from ungroup([]j:til count .imm.cls;essName;essDescr;essSlot);
    items:update skill:.imm.unalias{y first where{x=min x}first each x ss/:y except enlist""}'[essDescr;.imm.class2skills class]from items;
    `class xasc items};
.imm.procLegendaryItemsSrc:()!();
.imm.procLegendaryItemsSrc[`blogTight]:{[src]
    //Wizard
    //Foo (main hand): Bar
    .imm.cls:7 cut src;
    clsname:.imm.cls[;0];
    ess:trim 1_/:.imm.cls;
    .imm.procLegendaryItemsSrcCommon[clsname;ess]};
.imm.procLegendaryItemsSrc[`blogLoose]:{[src]
    //Wizard
    //Foo (main hand)
    //    Bar
    .imm.cls:13 cut src;
    clsname:.imm.cls[;0];
    ess:" "sv/:/:2 cut/:trim 1_/:.imm.cls;
    .imm.procLegendaryItemsSrcCommon[clsname;ess]};
.imm.procLegendaryItemsSrc[`forumLoose]:{[src]
    //Wizard
    //Foo (main hand)
    //Bar
    .imm.cls:13 cut src;
    clsname:.imm.cls[;0];
    ess:": "sv/:/:2 cut/:1_/:.imm.cls;
    .imm.procLegendaryItemsSrcCommon[clsname;ess]};
.imm.procLegendaryItems:{[ver]
    //ver:`blogLoose
    if[type[ver]<>neg type key .imm.procLegendaryItemsSrc;'"bad ver"];
    if[not ver in key .imm.procLegendaryItemsSrc;'"bad ver"];
    src:read0`$":",.imm.dataPath,"/leg_item_input.txt";
    src:ssr/[;("’";"\342\200\257");"' "]each src except enlist"";
    divider:first where src like"====*";
    if[null divider;{'x}"divider not found"];
    mt:divider#src;
    mtd:(!). flip": "vs/:mt;
    if[not "Update Date" in key mtd;{'x}"can't find update date"];
    .imm.updateDateUS:mtd["Update Date"];
    if[not "Difficulty" in key mtd;{'x}"can't find difficulty"];
    difficulty:mtd"Difficulty";
    src:(divider+1)_src;
    items:.imm.procLegendaryItemsSrc[ver][src];
    if[count badSkill:select from items where 0=count each skill;{'x}"unknown skill for: ",", " sv exec essName from badSkill];
    slotMap:(exec slotname!slotname from .imm.slotNames),(exec slotnameAlias!slotname from .imm.slotNames where 0<count each slotnameAlias);
    items:update essSlot:slotMap essSlot from items;
    updInfo:();
    updInfo,:enlist"======UPDATE INFO======";
    updInfo,:{"**'''{{Di|",x[`class],"}}''': ",", "sv "[[",/:x[`essName],\:"]]"}each 0!select essName by class from items;
    updInfo,:enlist"======legIntems.csv======";
    updInfo,:(",")0:select name:essName, class, slot:essSlot,count[i]#enlist difficulty,retired:0b from items;
    updInfo,:raze .imm.legItemPage each items;
    (`$":",.imm.dataPath,"/leg_item_output.txt")0:updInfo};

.imm.wiki:"https://diablo.fandom.com/";
.imm.wikiapi:.imm.wiki,"api.php";
.imm.userAgent:"gyorokpeter wiki editing script";
.imm.cookieJar:getenv[`TEMP],"/mw-cookies.txt";

.imm.loginTime:-0Wp;
.imm.loginExpiry:0D12;
.imm.mwLogin:{
    if[.z.P<.imm.loginTime+.imm.loginExpiry;:"already logged in"];
    userpass:read0(`$":",.imm.dataPath,"/fandom-credentials.txt");
    //format: user on first line, pw on 2nd line
    cookieJarH:`$":",.imm.cookieJar;
    if[{x~key x}cookieJarH;hdel cookieJarH];
    cr:"\n"sv system"curl -sS --location --retry 2 --retry-delay 5 --cookie-jar ",.imm.cookieJar
        ," --user-agent \"",.imm.userAgent,"\" --keepalive-time 60 --header \"Accept-Language: en-us\""
        ," --header \"Connection: keep-alive\" --compressed --request \"GET\" \"",.imm.wikiapi,"?action=query&meta=tokens&type=login&format=json\"";
    token:.j.k[cr][`query;`tokens;`logintoken];
    if[10h<>type token;{'x}"failed to get login token"];
    cr2:os.proc.start[("curl";"-sS";"--location";"--cookie";.imm.cookieJar;"--cookie-jar";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
        "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";"--compressed";"--form";"action=login";"--form";"lgname=",userpass 0;
        "--form";"lgpassword=",userpass 1;"--form";"lgtoken=",token;"--form";"format=json";"--request";"POST";.imm.wikiapi);([stdout:`str])];
    if[not .j.k[cr2`stdout][`login;`result]~"Success";{'x}"failed to log in"];
    cr3:os.proc.start[("curl";"-sS";"--location";"--cookie";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
        "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";"--compressed";
        "--request";"GET";.imm.wikiapi,"?action=query&meta=tokens&format=json");([stdout:`str])];
    .imm.token:.j.k[cr3`stdout][`query;`tokens;`csrftoken];
    if[10h<>type .imm.token;{'x}"failed to get csrf token"];
    .imm.loginTime:.z.P;
    };
.imm.mwRelogin:{
    .imm.loginTime:-0Wp;
    .imm.mwLogin[];
    };

.imm.wikiRetireItem:{[item;updateDate]
    //item:"Caress of the Forbidden"
    //updateDate:"August 12, 2026"
    .imm.mwLogin[];
    cr:os.proc.start[("curl";"-sS";"--location";"--cookie";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
        "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";"--compressed";.imm.wiki,"/",.h.hu[item],"?action=raw");([stdout:`str])];
    if[0<>cr`status;{'x}"failed to get page"];
    page:oldpage:cr`stdout;
    if[any page>=127;{'x}"page not fully ascii"];
    modernStyle:1=count tmplPoss:lower[page]ss"{{dilegitemheader|";
    if[modernStyle;
        if[0=count page ss"retired=1";
            tmplPos:first tmplPoss;
            tmplEndPoss:page ss"}}";
            tmplEndPos:first tmplEndPoss where tmplEndPoss>tmplPos;
            page:(tmplEndPos#page),"|retired=1",tmplEndPos _page;
        ];
    ];
    if[not modernStyle;
        intro:"is a [[Legendary";
        if[0=count page ss "was a [[][[]Legendary";
            if[1<>count introPoss:lower[page] ss ssr[lower intro;"[[]";"[[]"];{'x}"unknown page format"];
            introPos:first introPoss;
            page:(introPos#page),"was a [[Legendary",(introPos+count intro) _page;
        ];
        isBuffPresent:1=count page ss "adds a buff";
        isBuffPast:1=count page ss "added a buff";
        $[isBuffPresent or isBuffPast;[
            if[isBuffPresent;page:ssr[page;"adds a buff";"added a buff"]];
        ];[
            isTransformPresent:1=count page ss "enables the player";
            isTransformPast:1=count page ss "enabled the player";
            $[isTransformPresent or isTransformPast;[
                if[isTransformPresent;page:ssr[page;"enables the player";"enabled the player"]];
            ];[
                {'x}"unknown page format";
            ]];
        ]];
        if[0=count lower[page]ss"{{obsolete}}";
            page:"{{obsolete}}\n",page;
        ];
    ];
    if[0=count page ss"This essence was retired";
        hasHistory:1=count page ss"==History==";
        if[not hasHistory;
            if[1<>count catPoss:page ss"\n\n{{C|Legendary";
                if[1<>count catPoss:page ss"\n{{C|Legendary";
                    {'x}"unknown page format";
                ];
                catPos:first catPoss;
                page:(catPos#page),"\n",catPos _page;
                catPoss:page ss"\n\n{{C|Legendary";
            ];
            catPos:first catPoss;
            page:(catPos#page),"\n\n==History==",catPos _page;
        ];
        if[1<>count historyEnds:page ss"\n\n{{C|Legendary";{'x}"unknown page format"];
        historyEnd:first historyEnds;
        page:(historyEnd#page),$[hasHistory;"\n";""],"\nThis essence was retired in the {{DIUpdate|",updateDate,"}} update.",historyEnd _page;
    ];
    if[not page~oldpage;
        cr2:os.proc.start[("curl";"-v";"--location";"--cookie";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
            "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";
            "--compressed";"--form";"action=edit";
            "--form";"format=json";"--form";"title=",item;"--form-string";"text=",page; //can't get utf-8 to work
            "--form";"token=",.imm.token;"--request";"POST";.imm.wikiapi);([stdout:`str])];
        cr2k:.j.k cr2`stdout;
        if[not cr2k[`edit;`result]~"Success";{'x}"failed to edit page"];
    ];
    os.sleep 1000;  //for rate limiting
    };

.imm.wikiRetireItems:{
    src:read0`$":",.imm.dataPath,"/leg_item_retired_input.txt";
    src:ssr/[;("’";"\342\200\257");"' "]each src except enlist"";
    flip`class`name`descr!flip trim"\t"vs/:src;
    //load existing items from legItems.csv to generate retired list
    //collect errors from retiring each page
    //update legItems.csv only for successful retires, then return errors
    nyi;
    };

.imm.wikiCreateItemPage:{[item;cont]
    //from .imm.createItemPages
    //item:titles 0
    //cont:conts 0
    .imm.mwLogin[];
    cr:os.proc.start[("curl";"-sLi";"--location";"--cookie";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
        "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";"--compressed";.imm.wiki,"/wiki/",.h.hu[item],"?action=raw");([stdout:`str])];
    if[0<>cr`status;{'x}"failed to get page"];
    if[not cr[`stdout]like"*404 Not Found*";
        -1"already exists: ",item;
        :(::)]; //don't recreate existing page
    -1"creating page for ",item;
    run:1b;
    delay:1000;
    while[run;
        run:0b;
        cr2:os.proc.start[("curl";"-v";"--location";"--cookie";.imm.cookieJar;"--user-agent";.imm.userAgent;"--keepalive-time";"60";
            "--header";"Accept-Language: en-us";"--header";"Connection: keep-alive";
            "--compressed";"--form";"action=edit";
            "--form";"format=json";"--form";"title=",item;"--form-string";"text=","\n"sv cont; //can't get utf-8 to work
            "--form";"token=",.imm.token;"--request";"POST";.imm.wikiapi);([stdout:`str;stderr:`str])];
        cr2k:.j.k cr2`stdout;
        bad:0b;
        if[not cr2k[`edit;`result]~"Success";
            bad:1b;
            if[`error in key cr2k;
                if[cr2k[`error;`code]~"ratelimited";
                    bad:0b;
                    run:1b;
                    -1"rate limited - waiting for ",string[delay]," ms";
                    os.sleep delay;
                    delay*:2;
                ];
            ];
        ];
        if[bad;{'x}"failed to edit page"];
    ];
    };

.imm.createItemPages:{
    src:read0`$":",.imm.dataPath,"/leg_item_output.txt";
    pages:(where src like"*=PAGE: *")cut src;
    titles:last each"PAGE: "vs/:first each("="vs/:pages[;0])except\:enlist"";
    conts:1_/:pages;
    r:.imm.wikiCreateItemPage'[titles;conts];
    };

/
.imm.init[];
.imm.procLegendaryItems`blogTight
.imm.procLegendaryItems`blogLoose
.imm.procLegendaryItems`forumLoose
.imm.wikiRetireItem["Impact Event";"August 12, 2026"]