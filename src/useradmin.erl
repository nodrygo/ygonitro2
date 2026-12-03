%% -*- mode: erlang -*-
-module(useradmin).
-compile(export_all).
-include_lib("nitrogen_core/include/wf.hrl").


main() ->
case wf:user() /= undefined of 
    true  -> main_authorized();
    false -> wf:redirect_to_login("/login")
end.

main_authorized() ->#template { file="./priv/templates/bare.html" }.

title() -> "Administration Utilisateur".

% inner_body() ->
body() ->
    U=wf:user(),
    Log =  wf:f("INDEX Last Acces USER ~s DATE: ~s \n",[U, db:getSec2Date(db:getDTS())]),
    file:write_file("Logs",Log ,[append] ),
    Welcome=wf:f("Bienvenue à  <b>~s</b> sur le site <b>NODRYGO</b> ",[U]),
    [
    #panel { 
        class="div1",
        body=[
        #label { class=text20s,html_encode=true,body=[Welcome] },"&nbsp;&nbsp;",

        #button{text="DÉCONNEXION", class="button4", postback = logout_clicked},#br{},
        #button{ id=button, class="button3", text="Retour Menu principal" 
           ,image=lists:append(db:site(),"icons/48/back.png")
           ,click=#redirect{url="/index"}},         
     
	#panel{id=upaswd,
	       body=[ 
		     #label{text="Modifier votre mot de passe",class=h1s},#br{},
		     #label{text="ancien"}, #textbox{text="Ancien"},
	             #label{text="nouveau"},#textbox{text="nouveau"},
	             #button{text="confirmer"}	     
		    ]
	      },
	#panel{id=usalons,
	       body=[
		     #label{text="Gérer vos salons",class=h1s}
		    ]  
	      },
	#panel{id=ugrp,
	       body=[
		     #label{text="Gérer vos groups ",class=h1s}
		    ]}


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
