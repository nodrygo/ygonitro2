-module (ytest).
-include_lib("nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).

main() ->
    %keep session 
    case wf:user() /= undefined of 
        true  -> main_authorized();
        false -> wf:redirect_to_login("login")
    end.
    
main_authorized() -> #template { file="./priv/templates/bare.html" }.
    
title() -> "TEST YGO".

headline() -> "tygos".



body() ->
    F0 = "échec.jpg",
    %F3 = uri_string:normalize(Data),
    F4 = "DP/.private/.yvan/"++F0,
    F5 = uri_string:quote(F4),
    URL=F5,
[     
        #panel{ 
            id=blogs,    
            %class=div1,
            body=[  
            #button { id=button, class="button3", text="TEST URL", click=#redirect{url=URL} }
            ]
        }
]
.        