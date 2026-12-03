-module (partage).
-include_lib("../nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).
 
main() ->
    %%% default dir 
    case wf:user() /= undefined of 
        true  -> main_authorized();
        false -> wf:redirect_to_login("login")
    end.
    
main_authorized() -> 
    wf:state(curdir, "/"),  % current dir 
    wf:state(deftri,"-t "), %def tri alpha
    #template { file="./priv/templates/bare.html" }.
    
title() -> "PARTAGE FICHIERS".

pancontent()->
[ #panel{ 
     class=flexcontainer
    ,body= [ panfiles() , panviewer()]
          } 
]. 

panfiles()->
[  #panel{ id=filecontent
          ,class=divfiles        
          ,body=[viewCD()]
        }
].
panviewer()->
[   #panel{ id=newviewer
            ,class=divfileviewer
            ,body=[  #label{text="ZONE de visualisation ICI"}]
         }

].

panhead()->
[
#panel{id=panfileshead}
]. 

pantelecharger() ->
[   #panel{id=download
          ,class=divmsg
         % ,show_if=false
          ,body=[
                #label{class=text12, html_encode = true, body="téléchargez dans le <b>Dossier actuel:</b> <i>Sélectionner le fichier puis utiliser le bouton télécharger)"}
                ,#upload{
                    tag=doup,
                    droppable=true,
                    multiple = true,
                    file_text="Click pour sélectionner un/des fichier(s) sur votre ordi (évitez les accentsi/espaces)  ",
                    button_text="EXECUTER LE TELECHARGEMENT des fichiers sélectionnés" } 
               ]}
].

body() ->
 wf:wire(download, #hide{}),
[
  #flash{}
  ,#button{ id=button, class="button3", text="Retour Menu principal" 
           ,image=lists:append(db:site(),"icons/48/back.png")
           ,click=#redirect{url="/index"}}         
  ,pantelecharger()
  %,panbutton()
  ,panhead()
  ,#br{}
  ,pancontent()
].


whenDir(X)-> 
    IMG1=db:site()++"icons/24/folder.png", 
  
     [  
         #br{},
         #link{text =X ,class=text20,postback = {openDir,X},image=IMG1}
        %    "&nbsp;&nbsp;",
        % #button{text="open",image =IMG1,postback = {openDir,X}},
        %  #button{text="new dir",image =IMGADD,postback = createDir}
     ].    


whenFile(X,F) ->
    %https://nodrygo.ddnsfree.com/DP/famille/ygoDEV/ht01_basic.pdf
    Cur =  wf:state(curdir),
    %?PRINT(Cur),
    Path = Cur++"/" ++X,
%    EXT=string:lowercase(filename:postbackextension(F)),

   %  URL = db:site()++Path,
    URL2 =db:site(ext)++Path,
    %?PRINT(wf:f("WHENFILE URL ~s",[URL])),

%    case EXT of
%        ".pdf" -> U=URL,Tg=false, Post={download,X,F};
%        ".zip" -> U=URL,Tg=false, Post={download,X,F};
%         _     -> U=URL,Tg=false, Post={openFile,X,F}
%    end,
    IMG1=db:site()++"icons/24/document.png",
    %IMG2=db:site()++"icons/24/down.png",
    [   
        #br{},
        #link{text = X
             ,class=text20
             ,postback={viewFile,X,F} 
             ,new=false ,image=IMG1 },"&nbsp;&nbsp;",
        #link{title="Ouvrir dans nouvelle page "
             ,text =  "&#11015;"
            ,html_encode=false 
            ,class=text20
            ,url=URL2 ,new=true }
    ]   
    .    

%% pour chaque ligne du répertoire 
addLine(X,DIR) ->
    F=DIR++"/"++X,
    ISDIR =  filelib:is_dir(F),
 case ISDIR of 
     true ->  wf:insert_bottom(filecontent,whenDir(X));
     false ->  wf:insert_bottom(filecontent,whenFile(X,F))
end
.    

%   %%% LIRE LE REP.
showtele() ->
   wf:defer(bopentele, #show{}),
   wf:defer(zonenewdir,#show{}).

hidetele() ->
   wf:wire(download, #hide{}),	
   wf:defer(bopentele, #hide{}),
   wf:defer(zonenewdir,#hide{}).

%%%  pour chaque entréeAffichage des lignes 
viewCD() ->  
   {LF,DIR}=readCD(), %% liste de fichiers  
   IMGADD=db:site()++"/icons/24/add.png", 
   %%?PRINT("viewCD :"++DIR++"/"++LF),
   wf:update(panfileshead, [
           #button{  id = bopentele
	             ,text="OUVRIR/FERMER  la zone Télécharger un nouveau fichier "
                    ,title="TELECHARGER un nouveau fichier"
                    ,class=button1
                    ,postback={opentelecharger}}
         ,#hr{}
           , #label{html_encode=true, body="<b>Dossier  actuel:</b> ", class=text20db}
           , #mark{text=wf:state(curdir),class=text20db}
           , #br{}
           ,#br{}
	   ,#span{ id=zonenewdir
		  ,body=[         
                          #label{style="color: blue;",text="Nouveau dossier  à créer dans le dossier actuel: "}
	               ,  #label{style="color: blue",text="NOM du  dossier"}
                       ,  #textbox { id=newdirname, text="" }
                       ,  #button{id=bnewrep, text="Nouveau Dossier",image =IMGADD,postback = createDir}
		       ]}
           , #br{}
           , #dropdown { id=trier, value= wf:state(deftri),postback=tri , options=[
                    #option { value="-v ", text="Tri Alphabetique" },
                    #option { value="-vr ", text="Tri Alphabetique inverse" },
                    #option { value="-t ", text="Tri par Date" },
                    #option { value="-tr ", text="Tri par Date inverse" }]}
           ,#br{}        
           ,#hr{} ]),
    wf:update(filecontent, [#button{text="retour à la racine(MAISON)"
                                ,class=button1
                                ,image=db:site()++"icons/32/home.png"
                                ,postback={reloadDir,home} }
                            ,#br{}    
                            ,#button{ text="&#11014; Dossier  précédent"
                                ,title="Retour au dossier  précedent" 
                                ,html_encode=false 
                                ,class=button1
                                ,postback={reloadDir,back}}]),
    case wf:state(curdir) of 
	 ""  -> hidetele();
         "/" -> hidetele();	   
         "/GROUPES" -> hidetele();
	 _ ->showtele()  
   end,	 
 
   lists:map(fun(X) -> 
          addLine(X,DIR) 
   end, 
   LF).

%%%% A MODIFIER grosse modif  faire un newpartage.erl  
%%% créer une file list des répertoires et une des fichiers
%%% utiliser la file list des fichiers pour suivant/précédent 
%%% pour les fichiers pleine page utiliser un afficheur sans login avec un ID style newpartage/ID et  <- filename -> 
%% pour les GROUPES ajouer la possibilité de renommer effacher fichier et répertoires pour le créateur du groupe 
%%%
%%%
%%%
readCD() ->
   BASE = db:getBasePath(), %%%"/home/ygo/Site1/froot/",
   CURD =  wf:state(curdir),
   DIR = BASE ++ CURD,
   %TRI = wf:q(trier), % -t -t -r reverse
   TRI=  wf:state(deftri),  % "-v ",
   %%?PRINT(TRI),
   CurDir = db:getBasePath() ++ CURD, 
   CMD = "ls "++TRI++CurDir, 
   % ?PRINT(CMD),
   % ICI ON NE REND VISIBLE QUE les REPRTOIRES DU user du Groupe et Public
   % en mode si appartien à Group alord on le montre 
   %
   Res= os:cmd(CMD),
   {_,LF} = {ok, string:tokens(Res, "\n")},
   Priv = [".private/."++ wf:user()] ,
   LFC = case CURD of
      "" -> lists:append(LF,Priv);
      "/" -> lists:append(LF,Priv);
      _ -> LF
   end, 
   %FMT=io:format("~n IN READCD ~n  CURDIR: ~p  LFC: ~p ~n     LF: ~s ~n    Priv: ~s", [CURD,LFC,LF,Priv]), 
   %?PRINT(FMT),
   {LFC,DIR}.
   

   %% afficher TXT
viewerTXT(Filename,_TYPE)->
    Fdest = wf:f("~s~s/~s", [db:getBasePath(),wf:state(curdir),Filename ]),
    %?PRINT(Fdest),
    {ok,C}=file:read_file(Fdest),
    Content=mkd:mkd2html(C), 
    [ 
      
     #span{text="",body=[#hr{} ,Content],html_encode =false}
    ].

viewerIMG(URL)->
    [#span{ 
       body =  wf:f("<img src=~s   width =80%  ",[URL])
    }
    ]
      .
viewerVIDEO(URL,Type)->
   wf:f("<video width=70% hcontrols>
         <source src=~s   type='video/~s'></video>",[URL,Type])
. 
viewerOTHER(F) ->
  %wf:f(" <iframe height='700' width='600'  src='~s' title='VOIR AUTRE'></iframe> "
  wf:f(" <iframe height=600 width=100% src='~s' title='VOIR AUTRE'></iframe> "
       ,[F])
.


fileviewer(File)->
    %%File = db:space_encode("/"++Fbase) ,
    SiteExt = db:site(ext),
    EXT=string:lowercase(filename:extension(File)),
    Cur=wf:state(curdir),
    URL =db:space_encode( Cur++"/"++File),
    F= SiteExt++URL,
    %?PRINT(File ),
    %?PRINT(F),
    %LOG=wf:f("VOIR FICHIER: ~s  USER: ~s ",[F,wf:user()]),
    %?PRINT(LOG),
    wf:eager("document.documentElement.scrollTop = 0;"),
    case EXT of 
        ".txt"  -> viewerTXT(File,false);
        ".html" -> viewerTXT(File,true);

        ".jpg"  -> viewerIMG(F);
        ".jpeg" -> viewerIMG(F);
        ".png"  -> viewerIMG(F);
       % ".mp4"  -> viewerVIDEO(F,"mp4") ;
       % ".avi"  -> viewerVIDEO(F,"avi") ;
       % 
       % ".pdf"   -> ?PRINT(wf:f("OTHER File ~s",[F])), viewerOTHER(F);
        _ ->?PRINT(F),viewerOTHER(F) %[  #value{ text="désolé pas de visualiseur pour ce type de fichier -> utiliser DOWN" }]   
        
    end
    
%%%%ffmpeg -i newLeSang.avi   -acodec libmp3lame   LeSang.mp4

.

newRep(FullLocalName) ->
    FullName = db:getBasePath()++FullLocalName,
    CMD = "mkdir "++FullName,
    RES =  os:cmd(CMD),
    RES.

%%%%%%  LES EVENTS 

event({viewFile,X,_F}) -> 
    Proprio=false,
    wf:update(newviewer,[
     #panel{       
        body=[
          #label{ style="color: blue;",
                  html_encode=false,
                  text="Dossier en cours: "},
          #mark{text=X}, 
          "&nbsp;&nbsp;&nbsp;",
          #button{class=button1,show_if=Proprio, text="Renomer"},"&nbsp;",  
          #button{class=button1,show_if=Proprio, text="Effacer"},
          #hr{},
          fileviewer(X)
        ]}
    ])    %wf:wire(principal, #hide { effect=slide, speed=500 }),
    %wf:wire(fileviewer, #show { effect=slide, speed=500 }) 
  ;

event(tri)->
    T=wf:q(trier),
   % ?PRINT("POSTB TRI "),
   % %?PRINT(T),Width
    wf:state(deftri,T),
    viewCD()
;

event(createDir) -> 
    CurDir = wf:state(curdir),
    Name = wf:q(newdirname),
    FullLocalName = CurDir++"/"++Name,
    %?PRINT(Fullname), 
    case CurDir of
        ""  -> xf:flash("Non authorisé dans la racine"); 
        "/" -> xf:flash("Non authorisé dans la racine"); 
         _  -> case Name of
                 "" -> wf:flash("le nom ne peux pas être vide et sans accents évitez les espaces");
                _   -> newRep(FullLocalName)
              end
    end,                    
             
    viewCD()
;  
event({delfile,_File}) ->
   ?PRINT("DELETE")
;   
event({renfile,_OLD,_NEW}) ->
   ?PRINT("RENAME")
;   
event({openDir,X}) ->
    CurDir = wf:state(curdir),
    ?PRINT(wf:f("OPEN DIR ~s  name: ~s ",[CurDir,X])),
    CurDir1 =CurDir++"/"++X,	 
    NEWCURDIR = re:replace(CurDir1,"//","/", [global,{return,list}]),
    ?PRINT(NEWCURDIR),
    wf:state(curdir,NEWCURDIR),
    wf:update(newviewer,[]),
    viewCD()
 ;  
event({reloadDir,STAT}) ->
   F = filename:split(wf:state(curdir)),
   %File = filename:join(lists:droplast(F)),
   %LOG=wf:f("RELOAD: ~s ",[File]),
   %?PRINT(LOG),
   case STAT of  
       home -> wf:state(curdir,"/");
       back ->
              case F of 
                []    -> wf:state(curdir,"/");
                ["/"] -> wf:state(curdir,"/");
                ["/",".private",_] -> wf:state(curdir,"/");
                _  -> wf:state(curdir, filename:join(lists:droplast(F)))
              end  
   end, 
     
    wf:update(newviewer,[]),
   viewCD();    

event({dir_clicked,DIR}) -> 
     %?PRINT(DIR) ,
     %?PRINT(wf:user()),a
    DIR1 =re:replace(DIR,"//","/",[global,{return,list}]),
    wf:state_default(curdir, DIR1)
;

event({opentelecharger}) ->
    %?PRINT("OUVRIR TELECHARGER"),
    wf:wire(download, #toggle { effect=slide }),
    wf:flush()

;

event({closeTelecharger}) ->
    %?PRINT("FERMER TELECHARGER"),
    wf:wire(download, #hide{})
;


event(_) ->
    viewCD()           
.


%%%%%%%% UPLOAD PART 
start_upload_event(_Tag) ->
    %wf:flash(wf:f("Upload started with tag (~p)", [Tag])).
    ?PRINT("Téléchargement en cours").

finish_upload_event(_Tag, doup, _, _) -> 
    %wf:flash("Please select a file."),
    ok;

finish_upload_event(_Tag, FileName, LocalFileName, _Node) ->
    %FileSize = filelib:file_size(LocalFileName),
    %Forig = wf:f("~s/../scrath/~s", [db:getBasePath(),LocalFileName]), 
    Fdest1 = wf:f("~s~s/~s", [db:getBasePath(),wf:state(curdir),FileName ]), 
    %?PRINT(LocalFileName),
    %?PRINT(Fdest),
    %% use mv for pb utf8 latin 
   % ?PRINT("UPLOAD"),
   % ?PRINT(wf:user()), 
    Fdest = db:conv(Fdest1),
    
    file:rename(LocalFileName,Fdest),
    %wf:flash(wf:f("Uploaded file from ~s TO  ~s   ANCIEN NOM ~s", [LocalFileName, Fdest,LocalFileName ])),
    viewCD() .

%%% 78.114.234.179
%%% 198.235.24.38  f you would like to be excluded from our scans,
%%%     please send IP addresses/domains to: scaninfo@paloaltonetworks.com
%%% 31.59.58.209
%%%  overflow: auto;
