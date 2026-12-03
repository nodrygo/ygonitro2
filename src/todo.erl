%% -*- mode: erlang -*-
-module(todo).
-compile(export_all).
-include_lib("nitrogen_core/include/wf.hrl").


main() ->
case wf:user() /= undefined of 
    true  -> main_authorized();
    false -> wf:redirect_to_login("/login")

end.

main_authorized() ->#template { file="./priv/templates/bare.html" }.

title() -> "TO DO ".


% inner_body() ->
body() ->
    [
    #panel { 
        %style="border: 5px outset red;text-align: center;",
        class="divmsg",
        body=[
        #h1 { class="h1s",text="TO DO list"},
        #button { id=button, class="button3", text="Retour Menu", click=#redirect{url="/index"} },#br{},
        #label{html_encode=true ,class=text20,

                body= ["<p>
      <ul>
	<li> limiter les téléchargement avec un ° ordre et ne pas rendre les fichiers directement visible si pas connecté 
             utiliser une URL type show/ID/1234 avec limite dans le temps et le nombre de chargement   </li>
	<li> dans MKD automatiser le type de la :vidéo en utilisant l'extension du fichier </li>	       
	<li> utiliser un éditeur plus sophistiqué</li>	       
	<li> créer des groupes de visibilité pour les msg  et les répertoires dans la racine</li>  	       
        <li> BUG: le mode sroll pour revenir automatiquement en haut de page ne marche pas</li>
        <li> * créer un bouton répondre à un msg (1 seul niveau ?) et ouvrir le fil avec un double click sur le msg  à la mode X</li>
        <li> * créer un Bouton d'insertion automatique d'images et vidéo dans le texte des messages </li>
        <li> * <s>tenter de lancer le chat en automatique pas évident dans ce framework </s>
        (rappel <a href='https://nitrogenproject.com/' target='_blank'>Erlang/NITROGEN</a>)</li> 
        <li> * terminer la page blog (à affiner)</li>
        <li> * revoir la gestion des fichiers effacer/renomer dans <i>.private</i>,  effacer dans <i>Public</i> ??? </li>
        <li> * mettre liste de visibilité user dans .private/.XXX pour afficher le contenu à d'autres utilisateur sélectionnés </li>  
        <li> * se actions after any normal or eager priority wirré écrire le tout avec framework <b>common lisp </b> et base sql <i>(très très gros travail)</i> + migration de la base</li>
        <li> * utiliser <b>Markdown</b> à la place de <b>HTML</b> dans le formatage des messages et blogs ? ou créer un micro Makdown simplifié ? </li>
        <li> * ajouter la possibilité de créer/effacer des zones <b>sections</b> par utilisateur dans les  <b>BOOKMARKS</b></li>
     </ul>
<br>
<b>NOTE:<b> 
<a hreh='https://pdincau.wordpress.com/2013/03/27/an-interview-with-eugene-fooksman-erlang/?ref=highscalability.com' target='_blank'> Erlang et Yaws ont été utilisés pendant des années chez WhatApp ainsi que la base de données écrite en Erlang </a> 
mais je n'ai pas pour objectif de refaire ni X tweeter ni WhatApps ni les moyens d'Elon Musk;-)


pour les groupes dans msg on sélectionne le groupe visible ou par defaut Public
pour les groupes dans fichiers SEUL Public est visible par tous 
sinon les répertoires à la racines commençant par GrpUser sont visibles si le User/group contient le nom du Groupe
fire un page pour ajout suppression du groupe par le user en cours qui choisira qui appartient au groupe dans la liste des users 		       

        </p>
        "]}
        ]}
    ].



