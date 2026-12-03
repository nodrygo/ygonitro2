%% vim: ts=4 sw=4 et
-module(blogs).

-include_lib("nitrogen_core/include/wf.hrl").

-compile(export_all).

main() ->
    case wf:user() /= undefined of
        true ->
            main_authorized();
        false ->
            wf:redirect_to_login("login")
    end.

main_authorized() ->
    #template{file = "./priv/templates/bare.html"}.

title() ->
    "BLOGS: La lettre à lire".

headline() ->
    "Blogs".

body() ->
    {ok, TXT} = file:read_file("./priv/static/blogs/lettre.html"),
    TITRE = "<h2> BLOG EN COURS DE CONSTRUCTION <BR>",
    BLOG = "Autheur: <b>" ++ wf:user() ++ "</b><br>" ++ TITRE,
    [#panel{id = blogs,
            %class=div1,
            body =
                [#button{id = button,
                         class = "button3",
                         text = "Retour Menu",
                         click = #redirect{url = "/index"}},
                 #panel{id = bloglist,
                        %class=div1,
                        body =
                            [#label{body = ["<b>LISTE des BLOGS</b> "],
                                    html_encode = true,
                                    class = text25},
                             #br{},
                             #label{body = [BLOG]}]},
                 #panel{id = blogcontent,
                        class = divmsg,
                        body =
                            [#label{body = [TXT],
                                    class = text20,
                                    html_encode = true}]}]}].

readBlogcontent(Fname) ->
    {ok, Content} = file:read_file(Fname),
    wf:update(blogcontent, [Content]),
    wf:wire(bloglist, #hide{effect = slide, speed = 500}),
    wf:wire(blogcontent, #show{effect = slide, speed = 500}).
