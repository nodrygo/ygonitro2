-module (filepriv).
-include_lib("nitroinclude/db.hrl").
-include_lib ("nitrogen_core/include/wf.hrl").
-compile(export_all).

main() ->
    %%% default dir 
    case wf:user() /= undefined of 
        true  -> main_authorized();
        false -> wf:redirect_to_login("login")
    end.
main_authorized() ->
   true .	
