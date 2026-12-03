-module(db).
%%%%%%%%  ATTENTION NOUVELLE DB MSG PAS TERMINE
-include_lib("nitroinclude/db.hrl").
-include_lib("stdlib/include/qlc.hrl").
-include_lib("nitrogen_core/include/wf.hrl").

-compile(export_all).

%%% car DINGBAT UTF8 

sciseau() -> "&#9986;".
sedit() -> "&#9997;".
sredcross() -> "&#10060;".
sup() -> "&#11014;".
sdouwn() -> "&#11015;".
sheart() -> "&#10084;".
sblueheart()-> "&#128153;".
sgreenheart() ->"&#128154;".
syellowhert() -> "&#128155;".


% a refaire mais en BD par membre
categories() ->
    ["RECHERCHE", "SOCIAL", "MESSAGERIE", "PERSO", "PRESSES/JOURNAUX"]
.
 categories("yvan") ->
    ["SEARCH", "SOCIAL", "MAIL", "PERSO",
     "RUSSE", "PRESSES/JOURNAUX", 
      "DEV","DEV_ERLANG","DEV_CL","DEV_ELIXIR",
      "DEV_OCAML","DEV_JULIA","DEV_PHARO"]
;
 categories(User) ->
    ?PRINT(User),	 
    ["RECHERCHE", "SOCIAL", "MESSAGERIE", "PERSO", "PRESSES/JOURNAUX","AUTRES"] 
.


optioncat(Sel) ->
    [#dropdown{id = id_dropdown,
               value=Sel,
               options =
                   [#option{value = "RECHERCHE", text = "RECHERCHE"},
                    #option{value = "SOCIAL", text = "SOCIAL"},
                    #option{value = "MESSAGERIE", text = "MESSAGERIE"},
                    #option{value = "PERSO", text = "PERSO"},
                    #option{value = "PRESSES/JOURNAUX", text = "PRESSES/JOURNAUX"},
                    #option{value = "DEV", text = "DEV"},
                    #option{value = "DEV_ERLANG", text = "DEV_ERLANG"},
                    #option{value = "DEV_CL", text = "DEV_CL"},
                    #option{value = "DEV_ELIXIR", text = "DEV_ELIXIR"},
                    #option{value = "DEV_OCAML", text = "DEV_OCAML"},
                    #option{value = "DEV_PHARO", text = "DEV_PHARO"},
                    #option{value = "DEV_JULIA", text = "DEV_JULIA"}]}]
                    .
optioncat(User,Sel) ->
    Opt=createcat(User),	
    [#dropdown{id = id_dropdown,
               value=Sel,
               options = Opt}
    ].

createOption(Opt) ->
     #option{value = Opt, text = Opt}
.
createcat(User) -> 
  U = 	getCategoriesMembre(User),
  lists:map(fun(Opt) -> createOption(Opt) end ,U)
  %Options = [ createOption(X)  || X = U, U ]
.

%% TOKEN VAL 
token() ->  "42-8-30-07!".

i2s(X) ->
    integer_to_list(X).

conv(X) ->
    wf_convert:to_unicode_list(X).%%conv(X) -> wf_convert:html_encode(wf_convert:to_unicode_list(X)).

% DateTime in seconds
getDTS() ->
    DT = calendar:local_time(),
    calendar:datetime_to_gregorian_seconds(DT).

getSec2Date(Sec) ->
    {{Y, M, D}, {H, Mn, S}} = calendar:gregorian_seconds_to_datetime(Sec),
    wf:f("~4..0b/~2..0b/~2..0b ~2..0b:~2..0b:~2..0b ", [Y, M, D, H, Mn, S]).

% usage lecture des repertoire
getBasePath() ->
    "./priv/static/filespriv/".

site() ->
    %%% site is DEV or PROD
    case string:find(
             os:cmd("pwd"), "PROD")
    of
        nomatch ->
            "http://localhost:8888/"; %% we are in DEV
        _ ->
            "https://nodrygo.ddnsfree.com:5555/"  %% we are in PROD
    end.

site(ext) ->
    site() ++ "filespriv".

space_encode(Str) ->
    re:replace(Str, " ", "%20", [global, {return, list}]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%db:site()
%%% update DB
%%% ADD Messages : love nb ,love histo (list users love) , fil de discut
%%% si fil = 0 alors pas de réponse sinon = ID de origine
%%%
% update(db,rows )

%%% STAR DB FCT
%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
doq(Query) ->
    Fun = fun() -> qlc:e(Query) end,
    {atomic, Val} = mnesia:transaction(Fun),
    Val.

doWrite(Val) ->
    Fun = fun() -> mnesia:write(Val) end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.
doWrite(Table,Val) ->
    Fun = fun() -> mnesia:write(Table,Val,write) end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.

doRead(Val) ->
    Fun = fun() -> mnesia:read(Val) end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.
doRead(Table,Val) ->
    Fun = fun() -> mnesia:read(Table,Val) end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.

doDelete(Obj) ->
    Fun = fun() ->
             mnesia:dirty_delete_object(Obj)
          end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.
doDelete(Table,Obj) ->
    Fun = fun() ->
             mnesia:dirty_delete_object(Table,Obj)
          end,
    {atomic, Ret} = mnesia:transaction(Fun),
    Ret.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%   FIN DB FCT
%%% DB SALONS
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 
%%% getSalons()
%%% getUserSalon(User)
%%% delSalon(Name)
%%% createSalon(Name,User)
%%% optionsSalon(User)
%%%
%%% DB GROUPS par USER 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% getGrpUser(User) ->        % liste des Groups pour le User
%%%
%%% addGrpUser(User,Group) ->   % Ajoute Grp à User si pas déja prsésent
%%%
%%% delGrpUser(User,Group) ->   % a minima il doit toujours rester Public 
%%% 
%%%
%%%
%%% optionsGrp(User) ->  % crée la liste des group pour un user  

%%%% DB MEMBRES (USERS)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
deleteMembre(Nom) ->
    M = #users{nom = Nom,
                 pass = "_",
                 mail = "_",
                 tel = "_",
		 groups = "_",
		 categories="_" 
		},
    doDelete(membres,M).

allMembres() ->
    doq(qlc:q([X || X <- mnesia:table(membres)])).

getGroupsMembre(M) ->
    doq(qlc:q([{  X#users.groups
	       }
               || X <- mnesia:table(membres), X#users.nom == M])).

getCategoriesMembre(M) ->
    Res = doq(qlc:q([{  X#users.categories
	       }
               || X <- mnesia:table(membres), X#users.nom == M])),
    ?PRINT(Res),
    {Cat}=lists:nth(1,Res),
    Cat.

existMembre(M) ->
    doq(qlc:q([{  X#users.nom
		, X#users.pass
		, X#users.mail
		, X#users.tel
	        , X#users.groups
	        , X#users.categories}
               || X <- mnesia:table(membres), X#users.nom == M])).

%% par defaut 
createMembre(Nom, Pass, Mail, Tel) ->
      Grp =  ["PUBLIC"], 
      Cat =  ["SEARCH","SOCIAL","MAIL","PERSO","PRESSE"],
      createMembre(Nom, Pass, Mail, Tel,Grp,Cat).
%% Complet sert aussi pour la mise à jpur 
createMembre(Nom, Pass, Mail, Tel,Grp,Cat) ->
    M = #users{ nom = Nom,
                 pass = Pass,
                 mail = Mail,
                 tel = Tel,
		 groups=Grp,
		 categories=Cat
		},
    doWrite(membres,M).

updateMembrePass(M,Pass)->
	R =existMembre(M),
	?PRINT(R),
        case R of 
   	  [{Nom,_,Mail,Tel,Grp,Cat}] ->  createMembre(Nom, Pass, Mail, Tel,Grp,Cat) ;
	  _ -> false
       end.

%%%%%%%%%%%%%%%%%%%%%%
%%% %%% DB Messages 
%%% %%%%%%%%%%%%%%%%%%
deleteMsg(Nom, DT, Msg) ->
    M = #newmsg{datetime = DT,
                  membre = Nom,
		  format = "_" ,
                  message = Msg,
		  lovers = "_" ,
                  anwser = "_" },
    doDelete(M).

%% TEST {messages,63903237731,"TOTO","Message","html"}
%% db:upateMsg(63903237731,"TOTO","NEW v1").
updateMsg(ID, User, Msg) ->
    M = #newmsg{ datetime = ID,
                  membre = User,
		  format="html",
                  message = Msg,
		  lovers=[],
		  anwser=[]},
    doWrite(M).

%% db:getMsg(63903237731 ).  [{messages,63903237731,"TOTO","Message","html"}]
getMsg(ID) ->
    doq(qlc:q([X || X <- mnesia:table(messages), X#messages.datetime == ID])).

allMsg() ->
	Q1  = qlc:q([X || X <- mnesia:table(messages)]),
        Q2  = qlc:keysort(2,Q1),
	%QC =  qlc:cursor(Q1,2),
        %N  =  qlc:next_answers(QC, 2),
%io:format("next answer : ~w",[N]),	
       Fun = fun() -> qlc:e(Q2) end,
    {atomic, Val} = mnesia:transaction(Fun),
%	qlc:delete_cursor(QC),
Val.

existNewMsg() ->
    doq(qlc:q([X || X <- mnesia:table(messages), X#messages.datetime =< getDTS()])).

createMessage(Membre, Message, DT) ->
    %% createMessage("yvan","message 1 ").
    M = #newmsg { datetime = DT,
                  membre = Membre,
		  format = "html",
                  message = Message,
                  lovers = [],
		  anwser = [] 
		  } ,
    doWrite(M).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%% BOOKMARK
%%% tous les bookmarks pour 1 membre
getBookMark(ID) ->
    L=doq(qlc:q([X || X <- mnesia:table(bookmarks), X#bookmarks.oid  == ID])),
    lists:nth(1, L)
        .

allBookMark(Membre) ->
    doq(qlc:keysort(2,
                    qlc:q([X || X <- mnesia:table(bookmarks), X#bookmarks.membre == Membre]))).

existBookMark(OID, User) ->
    doq(qlc:q([X
               || X <- mnesia:table(bookmarks),
                  X#bookmarks.oid == OID,
                  X#bookmarks.membre == User])).

switchBookMark(OID, OLD ) ->
   %io:format("~nNEW ~w OLD ~w~n ",[OID,OLD]), 
   {_,OID1,M1, C1, L1, D1} = getBookMark(OID),
   {_,OID2,M2, C2, L2, D2} = getBookMark(OLD),
  createBookMark(OID2,M1, C1, L1, D1),
  createBookMark(OID1,M2, C2, L2, D2)
 .        

createBookMark(OID,Membre, Cat, Lien, Desc) ->
    %%  db:createBook("Yvan","Search","https://google.com","le bidule")
    %% IF OID false create else update 
    UOID  = case OID of
        0 ->  db:getDTS();
        _ -> OID
    end, 
    M = #bookmarks{oid = UOID,
                   membre = Membre,
                   cat = Cat,
                   link = Lien,
                   desc = Desc},
    doWrite(M).

deleteBookMark(OID, User) ->
    [B] = existBookMark(OID, User),
    %%  db:createBook("Yvan","Search","https://google.com","le bidule")
    doDelete(B).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%% %%%%%%%%% BLOGs
%%% %%%%%%%%%%%%%%%%%%%%%%%%
deleteBlog(OID, Membre) ->
    % metre try catch sur fichier
    File = "./blogs/" + Membre ++ integer_to_list(db:getDTS()) + ".txt",
    file:delete(File),
    M = #blogs{oid = OID,
               membre = "_",
               titre = "_",
               contenu = "_",
               date = "_",
               fichier = "_"},
    doDelete(M).

allBlogs() ->
    doq(qlc:q([X || X <- mnesia:table(blogs)])).

exitsBlog(OID, User) ->
    doq(qlc:q([X || X <- mnesia:table(blogs), X#blogs.oid == OID, X#membres.nom == User])).

createBlog(Membre, Titre, Contenu) ->
    % record  file dans rep blog
    % % metre try catch sur fichier
    Date = db:getDTS(),
    File = "./blogs/" + Membre ++ integer_to_list(db:getDTS()) + ".txt",
    file:write_file(File, Contenu),

    M = #blogs{oid = Date,
               membre = Membre,
               titre = Titre,
               contenu = Membre,
               date = Date,
               fichier = File},
    doWrite(M).    % try Fun of {ok,Res}
                   % }catch
                   %    _:_ -> false
                   % end
		   %

getParam(NAME) ->
    [Res]=doq(qlc:q([X#params.val || X <- mnesia:table(params), X#params.name == NAME])),
    Res.


addParam(NAME,VAL) ->
    P =#params{name=NAME,val=VAL},
   doWrite(P)    
.	

encode(Str)->
	%pour chaque Char dans Str
	% get recorder PLSalpha
	PL=db:getParam(pla),
	Res=[proplists:get_value([C],PL,[C])||C <- Str ],
	lists:flatten(Res)
.
decode(Str)->
	%idem  encode mais avec PLalpha
        PL=db:getParam(pls),
	Res=[proplists:get_value([C],PL,[C])||C <- Str ],
	lists:flatten(Res)
.
