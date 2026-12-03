-module(login).
-compile(export_all).

-include_lib("nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").


main() -> #template { file="./priv/templates/bare.html" }.

title() -> "Bienvenue sur LOGIN".

body() ->
    wf:wire(okButton, userTextBox, #validate { validators=[
        #is_required { text="Required" }
    ]}),
     wf:wire(okButton, passTextBox, #validate { validators=[
        #is_required { text="Required" }
    ]}),
   %wf:wire(okButton, passTextBox, #validate { validators=[
    %    #is_required { text="Required" },
    %    #custom { text="Hint:Login échoué vérifiez vos paramètres .", function=fun checkPassword/2 }
    %]}),
    [   #panel { 
        %style="border: 5px outset red;text-align: center;",
        class="div1",
        body=[
	    #flash{id=fid},  
            #h1{class="h1s",text="LOGINPAGE"},
            #p{},
            "
            Entrez votre <i>LOGIN et votre MOT DE PASSE ainsi que le JETON fourni </i> pour vous connecter
            ",
            #br{},
            #label { style="font-size: 24px;",text="Username:" }, #textbox{ style="font-size: 24px;",id=userTextBox, next=passTextBox }, 
            #br{},
            #label { style="font-size: 24px;",text="Password:" }, #password{style="font-size: 24px;",id=passTextBox, next=tokenTextBox },
            #br{},
            #label { style="font-size: 24px;",text="monJeton:" }, #password{style="font-size: 24px;",id=tokenTextBox, next=okButton },
            #br{},            
            %#button { id=okButton, text="OK",class="button2", postback=ok, enter_clicks=[userTextBox, passTextBox] },"<br>"
            #button { id=okButton, text="OK",class="button2", postback=ok},"<br>"
            %#link{body="Créer un nouveau compte ", url="/createlogin"}
        ]}
        ].


%checkPassword(_Tag, _Value) ->
checkPassword() ->
    User = wf:q(userTextBox),
    Pass = wf:q(passTextBox),
    Token =  wf:q(tokenTextBox),
    T = db:token(),
    ?PRINT(T),
    case T of 
        Token -> doLogin(User,Pass);
        _ -> false
    end.
   

doLogin(User,Pass) ->
    Val=db:existMembre(User),
    ?PRINT(Val),
    LOG=wf:f("USER : ~s tentative de  Connexion le ~s ",[User, db:getSec2Date(db:getDTS())]),
    ?PRINT(LOG),
    case Val of
        [] -> wf:clear_session(),false;
        [{U,P,_,_,_,_}] when U==User, P== Pass -> wf:user(User),true;
	_ -> false     
    end.
    
    
 event(ok) ->
        %User = wf:q(userTextBox),
        %wf:user(User),
        case checkPassword()  of
            true -> wf:session("nbmsgpage", 20), wf:redirect_from_login("/index");
	     _  ->   %%%% FlashID = wf:temp_id(),
		     wf:flash(fid, [#span {style="color:red", text="Désolé Login incorrect Veuillez ré essayer" }]),
                     wf:defer(fid, #hide{effect=blind, speed=5000 }),wf:flush()
	 end .
