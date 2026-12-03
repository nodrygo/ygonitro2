-module(managedb).

-include_lib("nitroinclude/db.hrl").
-include_lib("stdlib/include/qlc.hrl").
-include_lib("nitrogen_core/include/wf.hrl").

-compile(export_all).

%%% demo fct to update a table schema 
%%% test()->
%%%%  Transformer =
%%%%    fun(X)-> % when is_record(X, user) -> %previous users
%%%%        #userss{name = X#user.name,
%%%%             age = X#user.age,
%%%%             email = X#user.email,
%%%%            year = 1990}
%%%%  end,
%%%%  AF = mnesia:transform_table(user, Transformer,record_info(fields, userss),userss),
%%%%  mnesia:sync_transaction(AF).
%%% 
%% Vu dans MNESIA BOOK Page 22
%%%% -record(old, {key, val}).
%%%% -record(new, {key, val, extra}).
%%%% Transformer =
%%%%   fun(X) when record(X, old) ->
%%%%   #new{key = X#old.key,
%%%%   val = X#old.val,
%%%%   extra = 42}
%%%%   end,
%%%%   {atomic, ok} = mnesia:transform_table(foo, Transformer,
%%%%   record_info(fields, new),new),
%%% 
%%% 
%%%%vu dans test erlang sur GIT
%%%%    NewAttrs = record_info(fields, new_replica_management),
%%%%    Transformer =
%%%%        fun(Rec) when is_record(Rec, replica_management) -> 
%%%%		#new_replica_management{k = Rec#replica_management.k,
%%%%					v = Rec#replica_management.v,
%%%%					extra = Rec#replica_management.k * 2}
%%%%        end,
%%%%    ?match({atomic, ok}, mnesia:transform_table(Tab, fun(R) -> R end, Attrs)),
%%%%    ?match({atomic, ok}, mnesia:transform_table(Tab, Transformer, NewAttrs, new_replica_management)),

createGroups()->
    mnesia:delete_table(groups),
    mnesia:create_table(groups,
                        [{attributes, record_info(fields, groups)}, {disc_copies, [node()]}]).	
createSalons()->
    mnesia:delete_table(salons),
    mnesia:create_table(salons,
                        [{attributes, record_info(fields, salons)}, {disc_copies, [node()]}]).	
createMembres() ->
    mnesia:delete_table(membres),
    mnesia:create_table(membres,
                        [{attributes, record_info(fields, membres)}, {disc_copies, [node()]}]).

createBookmarks() ->
    mnesia:delete_table(bookmarks),
    mnesia:create_table(bookmarks,
                        [{attributes, record_info(fields, bookmarks)}, {disc_copies, [node()]}]).
createBlogs() ->
    mnesia:delete_table(blogs),
    mnesia:create_table(blogs,
                        [{attributes, record_info(fields, blogs)}, {disc_copies, [node()]}]).
createMsg() ->
    mnesia:delete_table(messages),
    mnesia:create_table(messages,
                        [{attributes, record_info(fields, messages)}, {disc_copies, [node()]}]).

%%%% pour créer une table message par salon 
createMsg(TABLE) ->
    mnesia:delete_table(TABLE),
    mnesia:create_table(TABLE,
                        [{attributes, record_info(fields, messages)}, {disc_copies, [node()]}]).
createParams() ->
    mnesia:delete_table(params),
    mnesia:create_table(params,
                        [{attributes, record_info(fields, params)}, {disc_copies, [node()]}]).


createNewMsg() ->
    mnesia:delete_table(newmsg),
    mnesia:create_table(newmsg,
                        [{attributes, record_info(fields, newmsg
                    )}, {disc_copies, [node()]}]).
creatALL() -> 
   createGroups(),
   createSalons(),
   createMembres(),
   createBookmarks(),
   createBlogs(),
   createMsg(),
   createParams().



%%%% -record(old, {key, val}).
%%%% -record(new, {key, val, extra}).
%%%% Transformer =
%%%%   fun(X) when record(X, old) ->
%%%%   #new{key = X#old.key,
%%%%   val = X#old.val,
%%%%   extra = 42}
%%%%   end,
%%%%   {atomic, ok} = mnesia:transform_table(foo, Transformer,
%%%%   record_info(fields, new),new),
%%%
%%%%  -record(users, {nom="", pass="",mail="",tel="",groups=["PUBLIC"],categories=["SEARCH","SOCIAL","MAIL", "PERSO", "PRESSE"]}).

updateUsers()->
   %NewAttrs = record_info(fields, users),
 Transformer =
   fun(X) when is_record(X, membres) ->
       #users{nom=X#membres.nom,
              pass = X#membres.pass,
	      mail = X#membres.mail,
	      tel = X#membres.mail,
              groups=["PUBLIC"],
              categories=["RECHERCHE","SOCIAL","MESSAGERIE", "PERSO", "PRESSE"]
	     }
   end,
   {atomic, ok} = mnesia:transform_table(membres, Transformer, record_info(fields, users),users).

%% update msg table to 
%% -record(messages,{datetime,membre,message,format="html"}).²
%% -record(newmsg,{datetime,membre,format="html",message,lovers=[],anwser=0}).

  transnmsg(X) when is_record(X,messages ) ->
       #newmsg{datetime = X#messages.datetime,
               membre   = X#messages.membre  ,
               message  = X#messages.message,
               format   = X#messages.format,
               lovers   = [],
               anwser   = 0
	     }
   .

updateMsg()->
 %TransformMsg =
 %  fun(X) when is_record(X,messages )->
 %      #newmsg{datetime=X#messages.datetime,
 %              membre = X#messages.membre  ,
 %	           format = X#messages.format,
 %              message = X#messages.message,
 %              lovers = []
 %	     }
 %   end,
   {A,R} = mnesia:transform_table(messages, transnmsg, record_info(fields,newmsg),newmsg),
   ?PRINT(A),?PRINT(R)
   .
 
%%%% add news filds 
%%%% updateMessages() ->
%%%
%%%
%%%
%%% 
%%%  CREATE TABLE ENCODAGE A NE FAIRE Q'UNE SEULE FOIS
%%%  et sauvegarder les property liste dans une table de paramètre
shuffle(List) -> shuffle(List, []).
shuffle([], Acc) -> Acc;
shuffle(List, Acc) ->
       {Leading, [H | T]} = lists:split(rand:uniform(length(List)) - 1, List),
       shuffle(Leading ++ T, [H | Acc]).

%%  CREER l'encodage le plus basique qui soit 
createPL()->
     ALPHA  = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ/éèçà1234567890",
     SALPHA =  shuffle(ALPHA),
     PLalpha = [{[Y],[Z]} || Y <- ALPHA && Z <-SALPHA ],
     PLSalpha = [{[Z],[Y]} || Y <- ALPHA && Z <-SALPHA],
     db:addParam(pla,PLalpha),
     db:addParam(pls,PLSalpha)
.


%   Alpha= ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ/éèçà1234567890".
%  AlphaS = shuffle).
%  AlphaS =>  "lpSBNELPgzKhexDwWtT/JcAsuOUqkifjCMrnQVZmXFbyvHRYaGodI"
%
% faire un dic pour chaque clé  un code 
% voir dict ou prolist  
%  PL = [{"a","z"},{b,"q"},{"d","g"} ].
%  proplists:get_value("a",PL).
%   NON PAS BON PL =  [{Y,Z} || Y <- AL , Z <-AS ]. 
%  PL3 =   [{[Y],[Z]} || Y <- AL  && Z <-AS ].
% proplists:get_value("a",P6).
%
% char :  $A. => 65   $\n. => 10   [65]. => "A"
%
