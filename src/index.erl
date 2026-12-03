%% -*- mode: erlang -*-
-module(index).
-compile(export_all).
-include_lib("nitrogen_core/include/wf.hrl").


main() ->
case wf:user() /= undefined of 
    true  -> main_authorized();
    false -> wf:redirect_to_login("/login")
end.

main_authorized() ->#template { file="./priv/templates/bare.html" }.

title() -> "Welcome to Nitrogen".

% body() ->
%     #container_12 { body=[
%         #grid_8 { alpha=true, prefix=2, suffix=2, omega=true, body=inner_body() }
%     ]}.


% inner_body() ->
body() ->
    U=wf:user(),
    Log =  wf:f("INDEX Last Acces USER ~s DATE: ~s \n",[U, db:getSec2Date(db:getDTS())]),
    file:write_file("Logs",Log ,[append] ),
    Welcome=wf:f("Bienvenue à  <b>~s</b> sur le site <b>NODRYGO</b> ",[U]),
    [
    #panel { 
        %style="border: 5px outset red;text-align: center;",
        class="div1",
        body=[
        %#h1 { class="h1s",html_encode=false,text=Wellcome},
        #label { class=text20s,html_encode=true,body=[Welcome] },"&nbsp;&nbsp;",

        #button{text="DÉCONNEXION", class="button4", postback = logout_clicked},#br{},

        #button { id=button, class="button3", text="vos Marque-Pages", click=#redirect{url="/bookmarks"} },#br{},
        #button { id=button, class="button3", text="Articles", click=#redirect{url="/blogs"} },#br{},
        #button { id=button, class="button3", text="Salon de Discussions", click=#redirect{url="/discussions"} },#br{},  
        #button { id=button, class="button3", text="fichiers partagés", click=#redirect{url="/newpartage"} },#br{},
        #button { id=button, class="button3", text="Documentation du site", click=#redirect{url="/docu"} },#br{},
        #button { id=button, class="button3", text="Gestion de mon compte", click=#redirect{url="/useradmin"} },#br{},
        #br{},
        #link{text ="Voir la TODO List",class=text20, url="/todo" }
        ]}
    ].

event(click) ->
    wf:replace(button, #panel {
        body="You clicked the button!",
        actions=#effect { effect=highlight }
    });

event(logout_clicked) -> 
    wf:clear_session(),
    ?PRINT("session déconnecté"),
    wf:redirect("/index").
