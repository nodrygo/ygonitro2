% pseudo markdown ligth
-module (mkd).

%-export([mkd2html/1]).
-compile(export_all).


mkd2html(Msg) ->
    
    Msg1=unicode:characters_to_binary(Msg),
    M0 = re:replace(Msg1,  ":photo'(.+)'(.*)!photo"   , "<image src='\\1' alt=\\2> " ,[global,{return,list}]),
    M1 = re:replace(M0,"\n","<br>",[global,{return,list}]),
    M2 = re:replace(M1,":n","<br>",[global,{return,list}]),
    
    %  :b bold !b   :i ital !i 
    M3 = re:replace(M2 ,   ":ital" , "<i>",[global,{return,list}]),
    M3a = re:replace(M3 ,   ":gras" , "<b>",[global,{return,list}]),
    M3b = re:replace(M3a,  "!ital" , "</i>", [global,{return,list}]),
    M3c = re:replace(M3b,  "!gras" , "</b>", [global,{return,list}]),
    M3d = re:replace(M3c , ":([b|i])" , "<\\1>",[global,{return,list}]),
    M3e = re:replace(M3d,  "!([b|i])" , "</\\1>", [global,{return,list}]),
  
    % replace title 1 à 6 
    M5 = re:replace(M3e,  ":h([1|2|3|4|5|6])"  , "<h\\1>", [global,{return,list}]),
    M6 = re:replace(M5,  "!h([1|2|3|4|5|6])"  , "</h\\1>", [global,{return,list}]),

    % LIEN :ahttp:// !a'source' texte lien à cliquer  !a 
    M7 = re:replace(M6,  ":lien'(.+)'(.*)!lien"  , "<a href='\\1' target=_blank > \\2 </a>" ,[global,{return,list}]),
    M7a= re:replace(M7,  ":a'(.+)'(.*)!a"  , "<a href='\\1' target=_blank > \\2 </a>" ,[global,{return,list}]),
    % video  
    M8 = re:replace(M7a,  ":video'(.+)\.(...)' (.*)!video"  
                        , "<video  \\3 controls><source src='\\1.\\2' type='video/\\2'></video>"
                       ,[global,{return,list}]),
    M8a = re:replace(M8 , ":s" , "<strong>",[global,{return,list}]),
    M8b = re:replace(M8a ,"!s" , "</strong>",[global,{return,list}]),
    M8c = re:replace(M8b , ":p" , "<p>",[global,{return,list}]),
    M8d = re:replace(M8c ,"!p" , "</p>",[global,{return,list}]),
    % to do last
    Ml0 = re:replace(M8d,":space","\\\&nbsp;",[global,{return,list}]),
    Ml1 = re:replace(Ml0,":_",":",[global,{return,list}]),
    Ml2 = re:replace(Ml1,"!_","!",[global,{return,list}]),    
    Res =unicode:characters_to_binary(Ml2,unicode,latin1),
%    erlang:display(Res),
    Res.

    testMKD() ->   
    MSG="""
:bNOUVEAU IL EST MAINTENANT POSSIBLE DE FORMATER LE TEXTE :i(voir les exemples ci dessous)!i !b    
:b comment créer un titre de h1 à h6 !b 
ici avec h5 :h5 :b NOUVEAU !b MINI SPEUDO MARKDOWN !h5
:b Version légère d'un formatage de texte par marqueurs !b
mettre :b:_i!b :i pour italique !i et :b!_i !b pour finir
mettre :b :_b pour passer en gras !_b !b pour finir

on peut les imbriquer :b :_b :_i !b :b :i Gras Italique !i !_i !_b !b pour finir

:b:_a!b pour insérer un lien entre simple apostrophe 'http://...' sans espaces puis nom du lien :b!_a!b
:b:_a!b'https://www.erlang.org' ERLANG.ORG :b!_a!b qui devient le lien ci dessous
:a'https://www.erlang.org' ERLANG.ORG !a 
 
:p
pour insérer une image :_img'http://avec le lien entre' sans espace comme
:b:_photo!b'https://www.erlang.org/doc/system/assets/logo.png' :b!_photo!b
qui devient  
:photo'https://www.erlang.org/doc/system/assets/logo.png' alt='Erlang' !photo
!p

ensuite la vidéo intégrée un peu plus compliqué car il faut impérativement définir le type  avant d'éventuels paramètres de taille ex:
:_video'https://nodrygo.ddnsfree.com:5555/filespriv//Public/vracVideoImg/chantDesPartisansOriginal.mp4'  width='320' height='240'!_video 
<i>ATTENTION 1 seul espace entre les parties </i>
:video'https://nodrygo.ddnsfree.com:5555/filespriv//Public/vracVideoImg/chantDesPartisansOriginal.mp4'  width=160 height=120!video 

:b un peu plus facile !b
Pour insérer une vidéo :b:iYOU TUBE!i!b allez sur la vidéo YT et click à droite dessus puis dans le menu sélectionner "copier le lien d'intégration" et le coller dans ce texte directement en changeant éventuellement la taille de la vidéo 
<iframe width="600" height="300" src="https://www.youtube.com/embed/R1BYiOv-Rgg" title="Présentation de Grok 4 par Elon Musk - Les experts sous le CHOC !" frameborder="0" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" referrerpolicy="strict-origin-when-cross-origin" allowfullscreen></iframe>

""",
    FMT=mkd:mkd2html(MSG),
    FMT2=  re:replace(FMT,"<br>","\n",[global,{return,list}]),
    io:format("~s",[FMT2]).
    %erlang:display(FMT).
    %

