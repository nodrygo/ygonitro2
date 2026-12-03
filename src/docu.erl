%% -*- mode: erlang -*-
-module(docu).
-compile(export_all).
-include_lib("nitrogen_core/include/wf.hrl").


main() ->
case wf:user() /= undefined of 
    true  -> main_authorized();
    false -> wf:redirect_to_login("/login")
end.

main_authorized() ->#template { file="./priv/templates/bare.html" }.

title() -> "Welcome to NoDrYgo ".


% inner_body() ->
body() ->
    [	
     #button{ id=button, class="button3", text="Retour Menu principal" 
           ,image=lists:append(db:site(),"icons/48/back.png")
           ,click=#redirect{url="/index"}}   	
    
    ,#h1{ class="h1s",html_encode=false,text="Documentation pour ce site"}
    ,#panel{
       style=" padding-left: 10px;",
       html_encode=false	
       ,body=[

     #span{text="",body=[getDoc()],html_encode =false}
       ]}
    ].


getDoc() ->
    {ok,C}=file:read_file("./priv/static/docs/doc.txt"),
    mkd:mkd2html(C). 

event(click) ->
    wf:replace(button, #panel {
        body="You clicked the button!",
        actions=#effect { effect=highlight }
    });

event(logout_clicked) -> 
    wf:clear_session(),
    wf:redirect("/index").
