%% vim: ts=4 sw=4 et
-module (bookmarks).
-include_lib("nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).
%%% 
main() ->
    wf:state(mode,true),     
    %keep session si déjà connecté
    case wf:user() /= undefined of 
        true  -> main_authorized();
        false -> wf:redirect_to_login("login")
    end.
    
main_authorized() -> #template { file="./priv/templates/bare.html" }.
    
title() -> "Mes Marques Pages".

togglecat(Cat)->
    wf:defer(Cat, #toggle{ effect=slide, speed=1 }).

createBookmarks() ->
  % if Stat true do togglecat  
  %  Cats =  case wf:user() of
  %          "yvan" ->  db:categories("yvan");
  %           _ -> db:categories()     
  %         end, 
    Cats = db:getCategoriesMembre(wf:user()),
    ?PRINT(Cats),
    %pour chaque categorie
    % on crée unee entré dans le body
    ALL =[createCat(C) ||C<-Cats] ,
    case wf:state(mode) of 
       true ->  [togglecat(C) ||C<-Cats];
       false ->  ?PRINT("no Stage change")  
    end,    
    wf:state(mode,false),
    ALL .

createCatID(Catid)->
[ #panel{
       id=Catid,
       body=[createlinks(Catid)]
 }]. 
   
createCat(Cat) ->
    % on crée un div qui affiche la categorie
    % puis on y insère la liste des bookmaks correspondant
    % avec createlink et on retoune la list du div corresondant with no / 
    Catid= re:replace(Cat,"/","",[global,{return,list}]),
    Catxt= "~~~~~~~~ "++Cat++" ~~~~~~~~",

    [
         #panel{ %style="text-align:justify",
                body=[
                     #br{},  
                     %#hr{},                   
                     #button{html_encode=false,
                            text=Catxt, 
                            style="width:80%;border-style:solid;border-width: 2px;background-color:lightCyan;color:green;font-size:16px;font-weight: bold;",
                            postback={switchcat,Catid}},
                    % create open/close DIV here with Id=Cat click action switch open/close   
                    createCatID(Catid)]}
   ].

%%tous les liens pour une catégorie
getlinks(Cat) ->
    % get all links for  categorie
    U =  wf:user(),
    Links = db:allBookMark(U),
    RES=lists:filtermap(fun(X)-> {_,_,_,C,_,_}=X,C  =:= Cat end , Links),
    RES.
    %%% faire une listes des UID uniquement ??    
    %%% 
%% crer les liens pour la catagorie 
createlinks(Cat) ->
    Liens =getlinks(Cat),
    % voir pour enregistrer les liens et précédent  sauf 1ier  
    dolinks(Liens,0,[]). 
    %[ createlien(C,0)|| C <- Liens].

%%%% pour tout lien crée la ligne avec aussi l'ancien OID 
dolinks([],_,Stack) -> 
    Stack;

dolinks([L|Rest],0,Stack) -> 
    {_,Newold,_,_,_,_}=L,
    dolinks(Rest,Newold,Stack++createlien(L,0));

dolinks([L|Rest],OLD,Stack) ->
   % io:format("~n links ~w  ~w ",[L,OLD ]),
   {_,Newold,_,_,_,_}=L,
    dolinks(Rest,Newold,Stack++createlien(L,OLD)).

%% Créer la ligne pour le lien 
createlien(CL,OLD) ->
    {_,OID,_,CAT,L,T} = CL,  
    Bup =  if  
              OLD > 0  ->   
                  [ #button{id=upBM,class="button1",html_encode = false
                          ,title="MONTER", text="&#11014;"
                          ,postback = {monter,CAT ,OID,OLD } } ]  ;
             true -> []     
    end, 

    % io:format("~nCREATE LIEN  CL ~w  old ~w  ",[Bup ,OLD]), 

    [#link{new=true,body=T,url=L },"&nbsp;","&nbsp;",
    Bup,"&nbsp&nbsp;",
     #button{id=editBM,class="button1",html_encode = false,title="MODIFIER", text="&#9997;Edit"
             ,postback = {modifier ,CL} },"&nbsp;",
     #button{id=delBM,class="button1",html_encode = false,title="SUPPRIMER", text="&#10060;Sup"  
            ,postback = {delBM,CAT,OID,T }},
     #br{}]
.

body() -> 
    U= wf:user(),
    UB=wf:f("Les Marques Pages de :  <b>~s</b> <i>(F5(reload) pour forcer mise à jour)</i>",[U]),
    
    [ 
        #panel { id=mainView,
        class="divbook",
        body=[
            
            #button{ id=button, class="button3", text="Retour Menu Principal", 
                      click=#redirect{url="/index"}},
            #panel{
                   id=popupcontent,
                   class=popuptext,
                   body=[]             
                   },
            #br{},
            #label { class=text20s,html_encode=true,body=[UB] },"&nbsp;&nbsp;",
            #button{class="button1",id=idaddBM,text="Ajouter",postback = btaddBM },
            #panel {id=allBM,
                    body=[createBookmarks()]}
        ]}
    ].

addBM(Bookm) ->
%    wf:wire(idconfirmer, tlibel, #validate { validators=[
%        #is_required { text="Required" }]}),
%    wf:wire(idconfirmer, tlien, #validate { validators=[
%            #is_required { text="Required" }]}),
   {_,OID,_User,CAT,LINK,LABEL}=Bookm,
[    #panel{
        id=popup,
        class=popuptext,
        body=[ 
          #label { class=text25,text="AJOUT/EDIT BOOKMARK"  },
          #table{ rows=[
            #tablerow { cells=[
              #tablecell {align = right,body = [#label{ style="font-size: 20px;text-align:right",text="Catégorie " }]},
              #tablecell {body = db:optioncat(wf:user(),CAT)}
                ]},
            #tablerow { cells=[  
              #tablecell { align = right,body = [#label{ style="font-size: 20px;text-align:right",text="Libellé " }]},
              #tablecell { body =  [#textbox{style="font-size: 18px;",id=tlabel,text=LABEL}]}
                ]},    
              #tablerow {cells=[   
                #tablecell { align = right,body =  [#label { style="font-size: 20px;text-align:right",text="lien" }]},
                #tablecell { body =  [ #textbox{ style="font-size: 18px;",id=tlink,text=LINK}]}
                ]}]},
               #button{ id=idannuler , text="Annuler" ,    postback=btannuler  },
               #button{ id=idconfirmer , text="Confirmer" , postback={btconfirmer,OID} }
             ]
    }
].  


event({switchcat,Cat}) ->
   wf:wire(Cat, #toggle{ effect=slide, speed=100 })
;

event(btaddBM) ->
  wf:update(popupcontent, addBM({"",0,"","SEARCH","", ""}))
  %wf:wire(popup, #show {})
;

event({monter,CAT ,OID,OLD }) ->
    ?PRINT("MONTER"),?PRINT(OID),?PRINT(OLD),
   db:switchBookMark(OID, OLD),
   CatContent = createCatID(CAT),
   wf:replace(CAT,CatContent)
   %wf:replace(allBM,createBookmarks())
   %wf:wire("window.location.reload();"),
   %wf:enable(allBm) 
   %wf:flush()
;    

event({modifier ,Bookm }) ->
   wf:eager("document.documentElement.scrollTop = 0;"),
   %wf:eager("obj('mainView').scrollTop = obj('mainView').scrollHeight;"),
   wf:flush(),
   %{_,OID,_,Cat,La,Li}=Bookm,
   %io:format("~n MODIFIER ~w cat=~s  label:~s Lien:~s ",[OID,Cat, La,Li]),
   wf:update(popupcontent, addBM(Bookm))
   %wf:defer(io:format("obj(~s).scrollTop = obj(~s).scrollHeight;",[Cat,Cat]))
  %wf:wire(popup, #show {})
;
event(btannuler) ->
    wf:update(popupcontent,[])
;

event({btconfirmer,OID}) ->
   % si OID 0 alors nouveau sinon modifier 
   U =  wf:user(),
   Cat   = wf:q(id_dropdown),
   Label   = wf:q(tlabel),
   Link  = wf:q(tlink),
   %io:format("~n confirmer OID = ~w",[OID]),
   db:createBookMark(OID,U,Cat,Link,Label),
   wf:state(mode,false),
   wf:update(popupcontent,[]),
   CatContent = createCatID(Cat),
   wf:replace(Cat,CatContent)
  % wf:replace(defer,allBM,createBookmarks())
;

event({delBM,CAT,OID,T}) ->
    wf:wire(#confirm { text="EFFACER "++T, postback={confirm_del,CAT,OID} })
   % wf:replace(defer,allBM,createBookmarks())
    ;
event({confirm_del,CAT,OID}) ->
    db:deleteBookMark(OID,wf:user()),
    CatContent = createCatID(CAT),
   wf:replace(CAT,CatContent)
    %?PRINT("lien effacé"),
    %wf:replace(defer,allBM,createBookmarks())
.   

