-module (fdiapo).
-include_lib("../nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).
 
main() ->
    %%% default dir 
    %%% wf:path()
   %S=wf:path_info(),
   S0= uri_string:unquote(wf:uri()),
   S1= string:split(string:split(S0, "/" ),"/"),
   S2=lists:last(S1),
   ?PRINT(S0),?PRINT(S2),
   L=string:split(S2,"/"),
   DP=db:decode(lists:last(L)),
   case DP of
       [] ->  wf:state(pos,1);
       _  ->  wf:state(pos,list_to_integer(lists:nth(1,L)))
   end	, 
   ?PRINT(DP),     
   wf:state(path,DP),
   #template { file="./priv/templates/bare.html" }
.
    
 
title() -> "DIAPORAMA".

body() ->
  P=(wf:state(path)),	
  case P of 
          [] ->   wf:state(pos,1),wf:state(path,"PUBLIC"),fileviewer("error404.html");	   
	  _  ->   getDirFiles(P)
  end,	
[#panel{
  class= "#grad{background-image: linear-gradient(red, yellow);}",  
  style= "Color: blue;",
  body=[
       #flash{},
       #panel{ id=ptete,
           class=divdiapo,
           body=[ #label{class="itext25",text="Désole rien à voir ici"}]},
       #panel{ id=pelem,
           class=divdiapo,
           body=[ ]
	     } 
       ]  
}].

   
getDirFiles(P) ->
   PATH="./priv/static/filespriv/", 	
   CMD = "ls -t "++PATH++P, 
   ?PRINT(CMD),
   Res= os:cmd(CMD),
   %?PRINT(Res),
   {_,LF} = {ok, string:tokens(Res, "\n")},
   %?PRINT(LF),
   Files=[F || F <- LF , filelib:is_regular(PATH++P++"/"++F)],
   %?PRINT(P),?PRINT(Files),
   case Files of
	[] ->  ?PRINT("NO FILES HERE") ;
	_  ->   wf:state(files,Files),
                 showfiles()
   end	 
.

showfiles() ->
  Files=wf:state(files) ,
  Max = length(Files), 
  N=wf:state(pos),
  %if (N > Max)  or (N < 1) -> wf:state(pos,1)  end , 	  
  NTH=wf:state(pos),
  FName = lists:nth(NTH,Files),
  HS = "&nbsp;&nbsp;",
  IMGB= lists:append(db:site(),"icons/48/back.png"),
  IMGN= lists:append(db:site(),"icons/48/next.png"),
  LBL=#label{text=FName,class="text25"},
  TETE = case NTH of
	1 when Max == 1 ->  LBL;	 
	1   -> [LBL,HS, 
		#button{image=IMGN,postback={nextf,Max}}];
	Max ->[#button{image=IMGB,postback=precf},HS, LBL];
	_   ->[#button{image=IMGB,postback=precf},HS, LBL,HS, 
	      #button{image=IMGN,postback={nextf,Max}} ]
 end,
 ELEM=[
          #hr{},
          fileviewer(FName)
     ],
  wf:update(ptete,[TETE]),
  wf:update(pelem,[ELEM])
.

  %% afficher TXT
viewerTXT(Filename)->
    P=wf:state(path),
    %?PRINT("wievertxt"),?PRINT(P),?PRINT(Filename),
    Fdest = db:getBasePath()++P++"/"++Filename ,
    %?PRINT(Fdest),
    {ok,C}=file:read_file(Fdest),
    Content=mkd:mkd2html(C), 
    [ 
      
     #span{text="",body=[#hr{} ,Content],html_encode =false}
    ].

viewerIMG(URL)->
    [#span{ 
       body =  wf:f("<img src=~s   width=600  ",[URL])
    }
    ]
      .
viewerVIDEO(URL)->
  [
    #video{ autoplay = false,
           url=URL,
           loop=false,
           preload=metadata,
        %  poster="/path/to/preview.png",
           controls=true
           }
  ]
  % wf:f("<video width=70% hcontrols>
  %       <source src=~s   type='video/~s'></video>",[URL,Type])
. 
viewerOTHER(F) ->
  wf:f(" <iframe class=\"divdiapo\" height=400 width=600 src='~s' title='VOIR AUTRE'></iframe> "
       ,[F])
.


fileviewer(File)->
    SiteExt = db:site(ext)++"/"++wf:state(path)++"/"++File,
    EXT=string:lowercase(filename:extension(File)),
    F =db:space_encode(SiteExt),
    %?PRINT(F),
    wf:eager("document.documentElement.scrollTop = 0;"),
    case EXT of 
        ".txt"  -> viewerTXT(File);
        ".html" -> viewerTXT(File);

        ".jpg"  -> viewerIMG(F);
        ".jpeg" -> viewerIMG(F);
        ".png"  -> viewerIMG(F);
        ".mp4"  -> viewerVIDEO(F);
        _ ->viewerOTHER(F)         
    end
. 
   
%%% Comment convetir 
    %%%%ffmpeg -i newLeSang.avi   -acodec libmp3lame   LeSang.mp4


%%% Comment convetir 
    %%%%ffmpeg -i newLeSang.avi   -acodec libmp3lame   LeSang.mp4

%%%%%%  LES EVENTS 
event(precf) ->
    Pos=wf:state(pos),
  %?PRINT("EVENT PRED"),?PRINT(wf:state(pos)),
    if Pos > 1  ->  wf:state(pos,Pos-1) end ,	
  %?PRINT("EVENT PRED"),?PRINT(wf:state(pos)),
    showfiles(),
    wf:flush();
event({nextf,Max}) ->
   % ?PRINT("EVENT NEXT"),
    Pos=wf:state(pos),
  %?PRINT("EVENT PRED"),?PRINT(wf:state(pos)),
    if Pos < Max  ->  wf:state(pos,Pos+1) end ,	
  %?PRINT("EVENT PRED"),?PRINT(wf:state(pos)),
    showfiles()
   % wf:flush()
    .
