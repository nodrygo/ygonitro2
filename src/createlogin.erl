-module(createlogin).
-compile(export_all).

-include_lib("nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").


main() -> #template { file="./priv/templates/bare.html" }.

title() -> "Welcome to site LOGIN".

body() ->
   
    wf:wire(okButton, userTextBox, #validate { validators=[
        #is_required { text="Required" }
    ]}),

    wf:wire(okButton, passTextBox, #validate { validators=[
        #is_required { text="Required" }
        %#custom { text="Hint:Login échoué vérifiez vos paramètres ", function=fun checkToken/2 }
    ]}),
    wf:wire(okButton, userToken, #validate { validators=[
      #is_required { text="Required" }
    ]}),
          
    [    
      #panel { 
        %style="border: 5px outset red;text-align: center;",
         class="div1",
         body=[
            #flash{},
            #h1{class="h1s",text="CREER UN NOUVEAU COMPTE UTILISATEUR"},
            "<br>vous avez besoin d'avoir un  jeton fourni par l'administrateur <br> champs avec * sont obligatoires &nbsp; 
             <br> évitez les espaces et caractères spéciaux dans le nom utilisateur </br>",
            #table{ rows=[
            #tablerow { cells=[
              #tablecell {align = right,body = [#label{ style="font-size: 24px;text-align:right",text="Nom utilisateur: * " }]},
              #tablecell {body = [#textbox{ style="font-size: 24px;",id=userTextBox, next=passTextBox }]}
                ]},
            #tablerow { cells=[  
              #tablecell { align = right,body = [#label{ style="font-size: 24px;text-align:right",text="Password: * " }]},
              #tablecell { body =  [#password{style="font-size: 24px;",id=passTextBox, next=userMail }]}
                ]},    
              #tablerow {cells=[   
                #tablecell { align = right,body =  [#label { style="font-size: 24px;text-align:right",text="Mail : " }]},
                #tablecell { body =  [ #textbox{ style="font-size: 24px;",id=userMail,text="", next=userTel}]}
                ]},
               #tablerow {cells=[   
                  #tablecell { align = right,body =  [#label {html_encode = true, style="font-size: 24px;text-align:right",text="Tel :" }]},
                  #tablecell { body =  [ #textbox{ style="font-size: 24px;",id=userTel,text="", next=userToken}]}
                  ]},  
              #tablerow {  cells=[              
                #tablecell {align = right, body =  [#label { style="font-size: 24px;text-align:right",text="le Jeton fourni: * "}]},
                #tablecell { body =  [#textbox{ style="font-size: 24px;",id=userToken,text="",next=okButton}]}
                ]}]
             },
            #button { id=okButton, text="OK",class="button2", postback=ok}
                   %   enter_clicks={userTextBox, passTextBox,userMail,codeCreate }
                     
                  
           ]}
        ].
        
checkToken() ->
   User  = wf:q(userTextBox),
   Pass  = wf:q(passTextBox),
   Mail  = wf:q(userMail),
   Tel   = wf:q(userTel),
   Token = wf:q(userToken),
   T = db:token(),
    case T of 
        Token ->   createCpt(User,Pass,Mail,Tel);
       _ -> wf:flash("Saisie incorrecte")
    end.

create_private() ->
  Priv = ".private/."++ wf:user(),
  CurDir = "/home/ygo/Site1/froot/" ++ Priv,
  CMD = "mkdir "++CurDir, 
   ?PRINT(CMD),
   Res= os:cmd(CMD),
   ?PRINT(Res),
 true  
.  
    
createCpt(User,Pass,Mail,Tel) ->
   Membre =   db:existMembre(User),
   case Membre of
     [] ->  db:createMembre(User,Pass,Mail,Tel),wf:user(User),create_private();
     _  ->  wf:flash("Le compte existe déjà"),false
   end .

 
    
event(ok) ->
  R=checkToken(),
  case R of
   true ->  wf:flash("Votre compte à été créé"),
            wf:redirect_from_login("/index");
   _ ->  wf:flash("Saisie incorrecte")
  end. 

