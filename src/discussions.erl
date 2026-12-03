%% vim: ts=4 sw=4 et
-module (discussions).
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).

main() ->
    case wf:user() /= undefined of 
        true  -> main_authorized();
        false -> wf:redirect_to_login("login")
    end.
    
    main_authorized() ->#template { file="./priv/templates/bare.html" }.
    

title() -> "nano X".

body() ->
    %% start auto 
    wf:defer(#event{postback = start_chat }), 
    [
        #panel { 
        id=maindiv,    
        class="div1",
        body=[
            #button { id=button, class="button3", text="Retour Menu", click=#redirect{url="/index"} },#br{},
            %#h1 { class="h1s",text="ON CAUSE ICI nano X simplifié" },
            #label{text="<b>la place où l'on cause</b> ",html_encode=false ,class=text25},
            #label{text=" une sorte de nano <b>X<b>",html_encode=false ,class=text20s},
            %right()
            #panel{id=chatwrapper, body=[
                  %   #button{postback=start_chat, text="Start Chat/Démarrer le CHAT",class=button7}
]}
                   
        ]}
    ].

right_step2(Chatroom) ->
[
    #p{},
    #label{text=" écrivez votre message ici ",html_encode=false ,class=text20s},
    #textarea {rows=5, id=messageTextBox, style="width:95%; font-size: 18px;" },
    #panel{ id=msgarea, body=[ writeArea(Chatroom) ]},
   % #textarea {rows=4, id=messageTextBox, style="width:LOGINPAGE95%;", next=sendButton },
   % #button { id=sendButton, text="ENVOYEZ", postback={chat,Chatroom} },
    #br{},
    #panel { id=chatHistory, class=chat_history }
].

writeArea(Chatroom) ->
[
    #button {class=button8 , id=sendButton, text="ENVOYEZ", postback={chat,Chatroom} }
].

editArea(Chatroom) ->
[
    #button {class=button8 , id=sendButton, text="ANNULER", postback={chatannule,Chatroom} },
    #button {class=button8 , id=sendButton, text="ENREGISTREZ", postback={chatupdateedit,Chatroom} }
] .

%%% LIST OF EVENTS FUNCS
event(start_chat) ->
Chatroom = "ChatRoom",
wf:state(chatroom,  Chatroom),
wf:replace(chatwrapper, right_step2(Chatroom)),
add_history(),
start_chat(Chatroom);

% event({updateHistory})->
%     add_history().


event({chatannule,Chatroom}) ->
    %?PRINT("chatcanceledit"),
    ?PRINT(wf:f("ANNULE ~s",[Chatroom])),
    wf:update(eager,msgarea, writeArea(Chatroom)) ,
    wf:session(currentMSGID,0),
    wf:set(messageTextBox, ""),
    wf:wire("obj('maindiv').scrollTop = obj('maindiv').scrollHeight;"),
    wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;")
; 

event({chatupdateedit,Chatroom}) -> 
    Chatroom = wf:state(chatroom),
    ID = wf:session(currentMSGID),
    U = wf:user(),
    Msg = wf:q(messageTextBox),
    %?PRINT("ChatUP"),?PRINT(ID),?PRINT(U),?PRINT(Msg) ,
    db:updateMsg(ID, U, Msg),
    wf:update(msgarea, writeArea(Chatroom)),
    wf:session(currentMSGID,0),
    wf:send_global(wf:state(chatroom), {updateHistory}),
    wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;"),
    wf:wire("obj('messageTextBox').focus(); obj('messageTextBox').select();"),
    wf:flush()    
;

event({ok,update,_User,ID,Msg}) ->
    ?PRINT(ID), ?PRINT(Msg),
    wf:wire("obj('messageTextBox').focus(); obj('messageTextBox').select();"),
    wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;"),
    wf:flush(),
    Chatroom = wf:state(chatroom),
    wf:update(msgarea, editArea(Chatroom)),
    wf:set(messageTextBox, Msg),
    wf:session(currentMSGID, ID)

    %SID = wf:session(currentMSGID),
    %?PRINT(SID)
;


event({ok ,del,U,ID,MsgText}) ->
    wf:wire(#confirm { text="Réellement EFFACER ce message", postback={ok ,confirm_del,U,ID,MsgText} })
;

event({ok ,confirm_del,U,ID,MsgText}) ->
    %?PRINT({ok ,del,U,DT,MsgText}),
     db:deleteMsg(U,ID,MsgText),
    %add_history(),
    wf:send_global(wf:state(chatroom), {updateHistory}),
    wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;"),
    wf:flush()
; 

event({chat,Chatroom}) ->
    Username = wf:user(),%% wf:q(userNameTextBox),
    case Username  of
        undefined -> false ;
         _ ->  wf:send_global(Chatroom, {message, Username,  wf:q(messageTextBox)})
    end ,

    wf:wire("obj('messageTextBox').focus(); obj('messageTextBox').select();"),
    wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;"),
    wf:flush()
 ;

event({reconnect, Chatroom}) ->
    wf:insert_bottom(chatHistory, [#p{}, #span{text=["Reconnection ",Chatroom], class=message }]),
    start_chat(Chatroom).

start_chat(Chatroom) ->
    add_history(),
    wf:wire(#comet{
      scope=global,
      pool=Chatroom,
      function=fun() -> start_chat_loop(Chatroom) end,
      reconnect_actions=[
          #event{postback={reconnect, Chatroom}}
      ]
  }).
  



%%%%%%%%%%%% add history 
add_history() ->
    OldM  = db:allMsg(),
    ?PRINT(OldM),
    wf:update(chatHistory, ""),
    lists:map(fun(X) -> {_DB,DT,U,_F,Msg,_lover,_anwser}=X,
                               add_message({U,Msg,DT})
                               end,        
             OldM).

   

start_chat_loop(_Chatroom) ->
%% add_message({"Connection au ",Chatroom}),
chat_loop().

chat_loop() -> 
receive 
    'INIT' ->
        %%% add DB history
        %% The init message is sent to the first process in a comet pool.
        true;
        %add_message("You are the only person in the chat room.");
    {updateHistory}  ->
        add_history(); 
    {message, Username, MsgText} ->
        DT = db:getDTS(),
        db:createMessage(Username,MsgText,DT),
        add_message({Username, MsgText,DT})
end,
%% Call with ?MODULE: prefix to survive code reloads
?MODULE:chat_loop().


 %edit_message(ID) -> 
 %Msg = db:getMsg(ID).

     
add_message(Message) ->
FormattedTerms = format_message(Message),
%wf:insert_bottom(chatHistory, FormattedTerms),
wf:insert_top(chatHistory, FormattedTerms),
wf:wire("obj('chatHistory').scrollTop = obj('chatHistory').scrollHeight;"),
wf:flush().

canDelete(Username) ->
    LU = wf:user(),
case Username of
    LU -> false;
    _ -> true
end
 .    
format_message(MsgText) ->
    %?PRINT(MsgText),
    {User,  Msg, DT}=MsgText,
    format_message(User, Msg ,DT )
    .

format_message(Username, MsgText, DT) ->
    U = wf:f("<b> ~s </b>", [Username]),
    D ="<i>&nbsp; Le :  "++db:getSec2Date(DT)++"&nbsp;&nbsp;</i>",
    Msg = mkd:mkd2html(MsgText),
    %%UM=unicode:characters_to_binary(MsgText),
    %%UMsg = re:replace(UM,"\n","<br>",[global,{return,list}]),
    %%  Msg = unicode:characters_to_binary(UMsg,unicode,latin1),
    wf:set(messageTextBox, ""),
    [#br{},
     #panel{ class=divmsggroup,
        body=[ 
        #label{text=U,html_encode=false ,class=text20}, #label{text=D,html_encode=false ,class=text12},
        #button{ class=button1
               , html_encode=false
               , title="MODIFIER"
               , text="&#9997;"
               , disabled=canDelete(Username)
               , show_if=not(canDelete(Username))
               , postback={ok,update, Username, DT , MsgText}  },  
         "&nbsp; &nbsp;",      
         #button{class=button1
                 , html_encode=false
                 , title="SUPPRIMER"
                 , text="&#10060;"
                 , disabled=canDelete(Username)
                 , show_if=not(canDelete(Username))
                 , postback={ok,del, Username, DT , MsgText}  },      
    #panel{id=encoding,text=Msg,html_encode=false,class=divmsg}
    ]}].


    
