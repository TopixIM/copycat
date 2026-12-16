
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:description |) (:init-fn 'app.client/main!) (:mode :js) (:reload-fn 'app.client/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |recollect/ |memof/ |respo-ui.calcit/ |ws-edn.calcit/ |cumulo-util.calcit/ |respo-message.calcit/ |cumulo-reel.calcit/ |respo-feather.calcit/ |alerts.calcit/ |js-ffi/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
    :server $ {} (:description |) (:init-fn 'app.server/main!) (:mode :native) (:reload-fn 'app.server/reload!) (:target :native)
      :feature-policy $ {}
      :modules $ [] |recollect/ |memof/ |ws-edn.calcit/ |cumulo-util.calcit/ |cumulo-reel.calcit/ |calcit-wss/ |calcit.std/
      :type-slots $ {}
  :files $ {}
    'app.client $ %{} 'FileEntry
      :defs $ {}
        '*states $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *states
            {} $ :cursor $ []
          :examples $ []
          :schema $ quote $ Ref (Map respo.schema/CoordKey respo.schema/StateValue)
        '*store $ %{} 'CodeEntry
          :doc "|Raw patch-twig transport cache: its heterogeneous wire values remain Dynamic here; components decode concrete application models before use. Do not store nominal DTOs in the patch base."
          :code $ quote $ defref *store (edn-diff/TwigVal :nil)
          :examples $ []
          :schema $ quote $ Ref edn-diff/TwigVal
        'connect! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect! ()
            let
                location $ js-ffi.browser/location-snapshot
                query $ shared/search-params-create $ :search location
                host $ .unwrap-or (shared/search-params-get query |host) (:hostname location)
                port $ .unwrap-or (shared/search-params-get query |port)
                  str $ :port config/site
                opened $ fn (event)
                  hint-fn $ Fn js-ffi.browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                  simulate-login!
                  , &unit
                closed $ fn (event)
                  hint-fn $ Fn js-ffi.browser/EventHost (-> Unit) (:features :io :js-ffi :state)
                  reset! *store $ edn-diff/TwigVal :nil
                  render-app!
                  println "|Lost connection!"
                  , &unit
              ws-edn.client/ws-connect-typed! (str |ws:// host |: port)
                ws-edn.client/ClientConfig :retry-base-ms None :retry-max-ms None :retry-jitter None :heartbeat-timeout-ms None :class-mapper $ {}
                ws-edn.client/ClientCallbacks :on-open (Some opened) :on-close (Some closed) :on-error None :on-data $ Some on-server-data
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'dispatch! $ %{} 'CodeEntry
          :doc "|Respo/wire boundary: local state and auth operations are handled directly; remote operations are converted by app.schema/op-to-wire before ws-send! so the wire keeps its legacy map shape."
          :code $ quote $ defn dispatch! (op)
            when
              and config/dev? $ match op
                (:states _cursor _state) false
                _ true
              println |Dispatch op
            match op
              (:states cursor s)
                do
                  reset! *states $ update-state-map-path @*states cursor s
                  render-app!
              (:effect/connect) (connect!)
              _ $ ws-send! $ app.schema/op-to-wire op
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            if config/dev? $ calcit.js/load-console-formatter!
            render-app!
            connect!
            on-page-touch $ fn ()
              match @*store
                (:nil) (connect!)
                _ &unit
              , &unit
            println "|App started!"
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            respo.ffi.browser/narrow-element $
              js-ffi.browser/query-selector |.app
              , .unwrap
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-server-data $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-server-data (raw)
            match (schema/decode-server-event raw)
              (:patch changes)
                do
                  when config/dev? $ println |Changes changes
                  match (edn-diff/try-patch-twig-val @*store changes)
                    (:ok next-store)
                      do (reset! *store next-store) (render-app!)
                    (:err err)
                      shared/console-error! $ str "|Patch failed: " $ edn-diff/twig-patch-error-message err
                  , &unit
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! ()
            if
              or
                .some? $ js-nullish->option client-errors
                .some? $ js-nullish->option server-errors
              show-hud! |error $ str client-errors &newline server-errors
              do (show-hud! |inactive |) (clear-cache!) (render-app!) (println "|Code updated.")
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render! (mount-target)
              comp-container @*states $ schema/decode-client-store @*store
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'show-hud! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn show-hud! (status message)
            let
                f $ js-cast hud! $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
              f status message
              , &unit
          :examples $ []
          :schema $ quote $ Fn String (JsNullish String) (-> Unit) (:features :js-ffi)
        'simulate-login! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn simulate-login! ()
            match
              storage-get $ :storage-key config/site
              (:some raw)
                do (println "|Found storage.")
                  match
                    try-parse-cirru-edn-as raw $ List String
                    (:ok items)
                      if
                        = 2 $ .len items
                        dispatch! $ app.schema/Op :user/log-in $ app.schema/Credentials :username
                          .unwrap $ .get items 0
                          , :password
                            .unwrap $ .get items 1
                        println "|Invalid storage credentials."
                    (:err detail) (println "|Failed to parse storage credentials:" detail)
                  , &unit
              (:none)
                do (println "|Found no storage.") &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.client
          :require
            respo.core :refer $ render! clear-cache! realize-ssr!
            app.comp.container :refer $ comp-container
            app.schema :as schema
            app.config :as config
            ws-edn.client :refer $ ws-connect! ws-send!
            cumulo-util.core :refer $ on-page-touch
            |bottom-tip :default hud!
            |./calcit.build-errors :default client-errors
            |../js-out/calcit.build-errors :default server-errors
            js-ffi.browser :refer $ storage-get
            js-ffi.shared :as shared
            recollect.edn-diff :as edn-diff
            respo.schema :as respo.schema
            respo.cursor :refer $ update-state-map-path
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (states store)
            match store
              (:none)
                div ({}) (comp-offline)
              (:some store)
                let
                    cursor $ []
                    query $ match (get states :data)
                      (:some data)
                        match data
                          (Map m)
                            match
                              get
                                decode-map-as m $ Map Tag schema/StateData
                                , :query
                              (:some query-value)
                                match query-value
                                  (String s) s
                                  _ |
                              (:none) |
                          _ |
                      (:none) |
                    view $ :view store
                    logged-in? $ match view
                      (:guest) false
                      (:authenticated _user _route _snippets _count _color) true
                    count-members $ match view
                      (:guest) None
                      (:authenticated _user _route _snippets n _color) (Some n)
                  div
                    {} $ :style $ merge ui/global ui/fullscreen ui/column
                      {} $ :background-color "|hsl(0,0%,96%)"
                    comp-navigation logged-in? count-members query cursor
                    match view
                      (:guest) (comp-login states)
                      (:authenticated user route snippets _count _color)
                        match route
                          (:home) (comp-list states snippets query)
                          (:create)
                            comp-editor (>> states :create) None
                          (:edit id)
                            comp-editor (>> states :edit) (get snippets id)
                          (:profile members) (comp-profile user members)
                          (:unknown router)
                            comp-unknown $ format-cirru-edn router
                    match view
                      (:guest) None
                      (:authenticated _user _route _snippets _count color)
                        Some $ comp-status-color color
                    if dev?
                      Some $ comp-inspect |Store store $ {} (:bottom 0) (:left 0) (:max-width |100%)
                      , None
                    comp-messages
                      schema/messages-to-wire $ :messages $ :session store
                      {}
                      fn (info d!)
                        hint-fn $ Fn (Map Tag respo-message.schema/MessageField)
                          Fn schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :session/remove-message $ match (get info :id)
                          (:some value) (decode-map-as value 'String)
                          (:none) (raise "|Missing message id")
                    if dev?
                      Some $ comp-reel (:reel-length store) ({})
                      , None
          :examples $ []
          :schema $ quote $ Fn (Map respo.schema/CoordKey respo.schema/StateValue) (Option schema/ClientStore) (-> respo.schema/Component) (:features :io :state)
        'comp-offline $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-offline ()
            div
              {} $ :style $ merge ui/global ui/fullscreen ui/column-dispersive
                {} $ :background-color $ :theme config/site
              div $ {} $ :style
                {} $ :height 0
              div $ {} $ :style
                {}
                  :background-image $ str "|url(" (:icon config/site) "|)"
                  :width 128
                  :height 128
                  :background-size :contain
              div
                {}
                  :style $ {} (:cursor :pointer) (:line-height |32px)
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :effect/connect
                <> "|No connection..." $ {} (:font-family ui/font-fancy) (:font-size 24)
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'comp-status-color $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-status-color (color)
            div $ {} $ :style
              let
                  size 24
                {} (:width size) (:height size) (:position :absolute) (:bottom 60) (:left 8) (:background-color color) (:border-radius |50%) (:opacity 0.6) (:pointer-events :none)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'comp-unknown $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-unknown (text) (<> text)
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component)
        'style-body $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-body
            {} $ :padding "|8px 16px"
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp <> div span >> button
            respo.comp.inspect :refer $ comp-inspect
            respo.comp.space :refer $ =<
            app.comp.navigation :refer $ comp-navigation
            app.comp.profile :refer $ comp-profile
            app.comp.login :refer $ comp-login
            respo-message.comp.messages :refer $ comp-messages
            cumulo-reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            app.schema :as schema
            app.config :as config
            app.comp.editor :refer $ comp-editor
            app.comp.list :refer $ comp-list
    'app.comp.editor $ %{} 'FileEntry
      :defs $ {} $ 'comp-editor
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-editor (states snippet)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List app.schema/StateKey
                  (:none) ([])
                state $ match (get states :data)
                  (:some raw-state)
                    match raw-state
                      (Map m)
                        decode-map-as m $ quote app.schema/SnippetDraft
                      _ $ match snippet
                        (:some item)
                          app.schema/SnippetDraft :title (:title item) :content $ :content item
                        (:none) (app.schema/SnippetDraft :title | :content |)
                  (:none)
                    match snippet
                      (:some item)
                        app.schema/SnippetDraft :title (:title item) :content $ :content item
                      (:none) (app.schema/SnippetDraft :title | :content |)
              div
                {} $ :style $ merge ui/flex ui/column
                  {} (:padding 16) (:overflow :auto)
                div
                  {} $ :style ui/column
                  div ({})
                    input $ {} (:style style/input)
                      :value $ :title state
                      :placeholder |Title
                      :on-input $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ {}
                          :title $ respo.core/event-value e
                          :content $ :content state
                  space-y 16
                  textarea $ {}
                    :style $ merge style/textarea $ {} (:min-width 720) (:min-height 400) (:font-family ui/font-code) (:font-size 12) (:line-height |16px)
                    :placeholder |Content
                    :value $ :content state
                    :on-input $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :states cursor $ {}
                        :title $ :title state
                        :content $ respo.core/event-value e
                space-y 16
                div
                  {} $ :style $ merge ui/row-parted
                    {} $ :width 800
                  button $ {}
                    :style $ merge style/button $ {}
                    :inner-text |Submit
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      match snippet
                        (:some item)
                          d! $ app.schema/Op :snippet/update $ app.schema/Snippet :id (:id item) :title (:title state) :content (:content state) :edited-at (:edited-at item) :copied-times (:copied-times item)
                        (:none)
                          d! $ app.schema/Op :snippet/create $ app.schema/SnippetDraft :title (:title state) :content (:content state)
                      d! $ app.schema/Op :states cursor $ {}
                      d! $ app.schema/Op :router/change $ app.schema/RouteRequest :name :home :data None :router None :title None
                  span $ {}
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Option app.schema/Snippet) (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.editor
          :require
            hsl.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp cursor-> <> div button span textarea input
            respo.comp.space :refer $ space-y
            app.style :as style
    'app.comp.list $ %{} 'FileEntry
      :defs $ {}
        'CardState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CardState (:hint? Bool)
          :examples $ []
          :schema $ quote StructDef
        'comp-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-card (states snippet)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List app.schema/StateKey
                  (:none) ([])
                hint? $ match (get states :data)
                  (:some raw-state)
                    match raw-state
                      (Map m)
                        :hint? $ decode-map-as m $ quote app.comp.list/CardState
                      _ false
                  (:none) false
                remove-plugin $ use-confirm-with (>> states :remove)
                  {} $ :text "|Sure to remove?"
                  fn (cursor state) (app.schema/Op :states cursor state)
              div
                {} $ :style style-card
                div
                  {} $ :style style-toolbar
                  div
                    {} $ :style ui/row
                    <> $ :title snippet
                    space-x 8
                    let
                        x $ :copied-times snippet
                      if (> x 0)
                        Some $ <> (str "|(" x "|)")
                          {} (:font-size 12)
                            :color $ hsl 0 0 80
                        , None
                    space-x 8
                    span
                      {} (:style ui/center)
                        :on-click $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn app.schema/Op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :router/change $ app.schema/RouteRequest :name :edit :data
                            Some $ :id snippet
                            , :router None :title None
                      comp-i :edit 14 $ hsl 200 80 70
                  span
                    {}
                      :style $ {} $ :color :red
                      :on-click $ fn (e d!)
                        hint-fn $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .show remove-plugin d! $ fn ()
                          d! $ app.schema/Op :snippet/remove $ :id snippet
                          , &unit
                        , &unit
                    comp-i :delete 14 $ hsl 0 80 70
                pre $ {}
                  :inner-text $ :content snippet
                  :style style-code-area
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    copy-text! $ :content snippet
                    d! $ app.schema/Op :snippet/count-usage $ :id snippet
                    d! $ app.schema/Op :states cursor $ {} (:hint? true)
                    js-ffi.browser/set-timeout!
                      fn ()
                        d! $ app.schema/Op :states cursor $ {} (:hint? false)
                        , &unit
                      , 2000
                    , &unit
                if hint?
                  div
                    {} $ :style $ {} (:position :absolute) (:bottom 16) (:left 16)
                      :background-color $ hsl 0 0 0
                      :color :white
                      :font-family ui/font-fancy
                      :padding "|0 8px"
                    <> |Copied
                  span $ {}
                .render remove-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States app.schema/Snippet (-> respo.schema/Component) (:features :io :state)
        'comp-list $ %{} 'CodeEntry
          :doc "|Render typed snippets; the Respo cursor tree keeps heterogeneous branch keys and values, while snippet fields remain concrete."
          :code $ quote $ defcomp comp-list (states snippets query)
            if (empty? snippets)
              div ({}) (comp-no-snippets)
              list->
                {} $ :style $ merge ui/row
                  {} (:padding 16) (:padding-bottom 120) (:align-items :flex-start) (:flex-wrap :wrap) (:overflow :auto)
                -> (map-entries snippets)
                  .filter $ fn (entry)
                    includes?
                      lower-case $ :title $ :value entry
                      lower-case query
                  .sort-by $ fn (entry)
                    hint-fn $ Fn (MapEntry String app.schema/Snippet) (-> Number)
                    negate $ :copied-times $ :value entry
                  .map $ fn (entry)
                    [] (:key entry)
                      comp-card
                        >> states $ :id $ :value entry
                        :value entry
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (Map String app.schema/Snippet) String (-> respo.schema/Component) (:features :io :state)
        'comp-no-snippets $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-no-snippets ()
            div
              {} $ :style $ {} (:font-family "|Josefin Sans")
                :color $ hsl 0 0 70
                :padding 16
                :font-size 20
              <> "|No snippets"
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Component)
        'copy-text! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn copy-text! (text)
            let
                f $ js-cast copy $ Fn String (-> Unit) (:features :js-ffi)
              f text
              , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> Unit) (:features :js-ffi)
        'style-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-card
            {} (:white-space :nowrap) (:text-overflow :ellipsis) (:overflow :hidden) (:line-height |24px) (:width 400) (:cursor :pointer) (:margin-right 16) (:margin-top 16) (:position :relative)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-code-area $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-code-area
            {} (:margin 0)
              :color $ hsl 0 0 50
              :padding 8
              :padding-top 40
              :font-size 12
              :border $ str "|1px solid " $ hsl 0 0 90
              :height 320
              :overflow :auto
              :line-height |18px
              :font-family ui/font-code
              :background-color :white
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'style-toolbar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-toolbar
            merge ui/row-parted $ {} (:width |100%) (:position :absolute) (:top 0) (:padding 8)
              :background-color $ hsl 0 0 100
              :border $ str "|1px solid " $ hsl 0 0 90
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.list
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp >> list-> <> div button span pre
            respo.comp.space :refer $ space-x
            respo.comp.inspect :refer $ comp-inspect
            feather.core :refer $ comp-icon comp-i
            |copy-to-clipboard :default copy
            app.js-ffi.text :refer $ lower-case
            respo-alerts.core :refer $ use-confirm-with
    'app.comp.login $ %{} 'FileEntry
      :defs $ {}
        'LoginState $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct LoginState (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'comp-login $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-login (states)
            let
                cursor $ match (get states :cursor)
                  (:some v)
                    decode-map-as v $ List app.schema/StateKey
                  (:none) ([])
                state $ match (get states :data)
                  (:some raw-state)
                    match raw-state
                      (Map m)
                        decode-map-as m $ quote app.comp.login/LoginState
                      _ initial-state
                  (:none) initial-state
              div
                {} $ :style $ style/merge-styles ui/flex ui/center
                div ({})
                  div
                    {} $ :style $ {}
                    div ({})
                      input $ {} (:placeholder |Username)
                        :value $ :username state
                        :style ui/input
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ {}
                            :username $ respo.core/event-value e
                            :password $ :password state
                    space-y 8
                    div ({})
                      input $ {} (:placeholder |Password)
                        :value $ :password state
                        :style ui/input
                        :on-input $ fn (e d!)
                          hint-fn $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          d! $ app.schema/Op :states cursor $ {}
                            :username $ :username state
                            :password $ respo.core/event-value e
                  space-y 8
                  div
                    {} $ :style $ {} (:text-align :right)
                    span $ {} (:inner-text "|Sign up")
                      :style $ merge style/link
                      :on-click $ on-submit (:username state) (:password state) true
                    space-x 8
                    span $ {} (:inner-text "|Log in")
                      :style $ merge style/link
                      :on-click $ on-submit (:username state) (:password state) false
          :examples $ []
          :schema $ quote $ Fn respo.schema/States (-> respo.schema/Component)
        'initial-state $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def initial-state (LoginState :username | :password |)
          :examples $ []
          :schema $ quote LoginState
        'on-submit $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-submit (username password signup?)
            fn (e dispatch!)
              hint-fn $ Fn respo.schema/RespoEvent
                Fn schema/Op $ -> Unit
                -> Unit
                :features :js-ffi
              dispatch! $ if signup?
                app.schema/Op :user/sign-up $ app.schema/Credentials :username username :password password
                app.schema/Op :user/log-in $ app.schema/Credentials :username username :password password
              js-ffi.browser/storage-set! (:storage-key config/site)
                format-cirru-edn $ [] username password
          :examples $ []
          :schema $ quote $ Fn String String Bool
            -> $ Fn respo.schema/RespoEvent
              Fn schema/Op $ -> Unit
              -> Unit
              :features :js-ffi
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.login
          :require
            respo.core :refer $ defcomp <> div input button span
            respo.comp.space :refer $ space-x space-y
            respo.comp.inspect :refer $ comp-inspect
            respo-ui.core :as ui
            app.schema :as schema
            app.style :as style
            app.config :as config
    'app.comp.navigation $ %{} 'FileEntry
      :defs $ {} $ 'comp-navigation
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-navigation (logged-in? count-members query parent-cursor)
            div
              {} $ :style $ merge ui/row-center
                {} (:height 48) (:justify-content :space-between) (:padding "|0 16px") (:font-size 16)
                  :border-bottom $ str "|1px solid " $ hsl 0 0 0
                  :font-family ui/font-fancy
              div
                {}
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :router/change $ app.schema/RouteRequest :name :home :data None :router None :title None
                  :style $ style/merge-styles ui/row-center $ {} (:cursor :pointer)
                <> $ :title config/site
                space-x 24
                div
                  {}
                    :style $ {} $ :cursor :pointer
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn app.schema/Op $ -> Unit
                        -> Unit
                      d! $ app.schema/Op :router/change $ app.schema/RouteRequest :name :create :data None :router None :title None
                  comp-i :plus 14 $ hsl 200 80 70
                space-x 24
                input $ {}
                  :style $ merge ui/input $ {} (:width 320)
                  :value query
                  :placeholder |Filter...
                  :on-input $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states parent-cursor $ {}
                      :query $ respo.core/event-value e
              div
                {}
                  :style $ {} $ :cursor |pointer
                  :on-click $ fn (e d!)
                    hint-fn $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :router/change $ app.schema/RouteRequest :name :profile :data None :router None :title None
                <> $ if logged-in? |Me |Guest
                space-x 8
                match count-members
                  (:some n)
                    <> $ str n
                  (:none) (<> |)
          :examples $ []
          :schema $ quote $ Fn Bool (Option Number) String (List app.schema/StateKey) (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.navigation
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.comp.space :refer $ space-x
            respo.core :refer $ defcomp <> action-> span div input
            app.config :as config
            feather.core :refer $ comp-i
            app.style :as style
    'app.comp.profile $ %{} 'FileEntry
      :defs $ {} $ 'comp-profile
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-profile (user members)
            div
              {} $ :style $ merge ui/flex
                {} $ :padding 16
              div
                {} $ :style $ {} (:font-family ui/font-fancy) (:font-size 32) (:font-weight 100)
                <> $ str "|Hello! " $ :name user
              space-y 16
              div
                {} $ :style ui/row
                <> |Members:
                space-x 8
                list->
                  {} $ :style ui/row
                  -> (map-entries members)
                    .map $ fn (entry)
                      [] (:key entry)
                        div
                          {} $ :style $ {} (:padding "|0 8px")
                            :border $ str "|1px solid " $ hsl 0 0 80
                            :border-radius |16px
                            :margin "|0 4px"
                          <> $ :value entry
              space-y 48
              div ({})
                button
                  {}
                    :style $ merge ui/button
                    :on-click $ fn (e d!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      js-ffi.browser/location-replace! $ str
                        :origin $ js-ffi.browser/location-snapshot
                        , |?time= $ js-ffi.shared/now-ms
                  <> |Refresh
                space-x 8
                button
                  {}
                    :style $ merge ui/button $ {} (:color :red) (:border-color :red)
                    :on-click $ fn (e dispatch!)
                      hint-fn $ Fn respo.schema/RespoEvent
                        Fn schema/Op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      dispatch! $ schema/Op :user/log-out
                      js-ffi.browser/storage-remove! $ :storage-key config/site
                  <> "|Log out"
          :examples $ []
          :schema $ quote $ Fn schema/UserView (Map Number String) (-> respo.schema/Component)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.profile
          :require
            respo-ui.core :refer $ hsl
            app.schema :as schema
            respo-ui.core :as ui
            respo.core :refer $ defcomp list-> <> span div button
            respo.comp.space :refer $ space-x space-y
            app.config :as config
            js-ffi.browser :as js-ffi.browser
            js-ffi.shared :as js-ffi.shared
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $
              get-env |mode
              , .unwrap-or |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            app.schema/SiteConfig :storage-key |copycat :storage-file |copycat.cirru :port 11012 :title |Copycat :icon |http://cdn.tiye.me/logo/copycat.png :theme |#eeeeff
          :examples $ []
          :schema $ quote app.schema/SiteConfig
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
          :require $ app.util :refer $ get-env!
    'app.js-ffi.text $ %{} 'FileEntry
      :defs $ {} $ 'lower-case
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn lower-case (text)
            js-ffi.contract/expect-string |String.toLowerCase $ js/String.prototype.toLowerCase.call text
          :examples $ []
          :ffi $ {} (:backend :js) (:target :browser)
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.js-ffi.text
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'ClientRoute $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ClientRoute (:home) (:create) (:edit String)
            :profile $ Map Number String
            :unknown EdnValue
          :examples $ []
          :schema $ quote EnumDef
        'ClientStore $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct ClientStore (:session app.schema/Session) (:reel-length Number) (:view app.schema/ClientView)
          :examples $ []
          :schema $ quote StructDef
        'ClientView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ClientView (:guest)
            :authenticated app.schema/UserView app.schema/ClientRoute (Map String app.schema/Snippet) Number String
          :examples $ []
          :schema $ quote EnumDef
        'Credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Credentials (:username String) (:password String)
          :examples $ []
          :schema $ quote StructDef
        'Database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Database
            :sessions $ Map Number app.schema/Session
            :users $ Map String app.schema/User
            :snippets $ Map String app.schema/Snippet
          :examples $ []
          :schema $ quote StructDef
        'Message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Message (:id String) (:text String)
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Client dispatch Op bound to the :dispatch-op type slot. Local variants stay in the browser; remote variants carry the same nominal payload types as ServerOp, and op-to-wire converts them to the legacy anonymous-enum map form before sending."
          :code $ quote $ defenum Op
            :states (List app.schema/StateKey) (JsNullish app.schema/StateData)
            :effect/connect
            :session/remove-message String
            :user/log-in app.schema/Credentials
            :user/sign-up app.schema/Credentials
            :user/log-out
            :router/change app.schema/RouteRequest
            :snippet/create app.schema/SnippetDraft
            :snippet/update app.schema/Snippet
            :snippet/remove String
            :snippet/count-usage String
          :examples $ []
          :schema $ quote EnumDef
        'OpWireField $ %{} 'CodeEntry
          :doc "|Fields of the legacy anonymous router-change wire map."
          :code $ quote $ defunion OpWireField Tag String
          :examples $ []
        'RouteRequest $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct RouteRequest (:name Tag)
            :data $ Option String
            :router $ Option Unit
            :title $ Option String
          :examples $ []
          :schema $ quote StructDef
        'ServerEvent $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerEvent
            :patch $ List edn-diff/TwigChange
          :examples $ []
          :schema $ quote EnumDef
        'ServerOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum ServerOp (:session/connect) (:session/disconnect) (:session/remove-message String) (:user/log-in app.schema/Credentials) (:user/sign-up app.schema/Credentials) (:user/log-out) (:router/change app.schema/RouteRequest) (:snippet/create app.schema/SnippetDraft) (:snippet/update app.schema/Snippet) (:snippet/remove String) (:snippet/count-usage String) (:reel/reset) (:reel/merge) (:effect/persist) (:unknown EdnValue)
          :examples $ []
          :schema $ quote EnumDef
        'Session $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Session (:id Number)
            :user-id $ Option String
            :nickname $ Option String
            :router app.schema/RouteRequest
            :messages $ Map String app.schema/Message
          :examples $ []
          :schema $ quote StructDef
        'SiteConfig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SiteConfig (:storage-key String) (:storage-file String) (:port Number) (:title String) (:icon String) (:theme String)
          :examples $ []
          :schema $ quote StructDef
        'Snippet $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct Snippet (:id String) (:title String) (:content String) (:edited-at Number) (:copied-times Number)
          :examples $ []
          :schema $ quote StructDef
        'SnippetDraft $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct SnippetDraft (:title String) (:content String)
          :examples $ []
          :schema $ quote StructDef
        'SnippetWireValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion SnippetWireValue String Number
          :examples $ []
        'StateData $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateData Bool String Number Tag (List app.schema/StateData) (Map app.schema/StateKey app.schema/StateData)
          :examples $ []
          :schema $ quote UnionDef
        'StateKey $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateKey Tag String Number
          :examples $ []
          :schema $ quote UnionDef
        'User $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct User (:id String) (:name String) (:password String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'UserView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct UserView (:id String) (:name String)
            :nickname $ Option String
            :avatar $ Option String
          :examples $ []
          :schema $ quote StructDef
        'WireOp $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum WireOp
            :session/remove-message $ Map Tag String
            :user/log-in $ List String
            :user/sign-up $ List String
            :user/log-out
            :router/change $ Map Tag app.schema/OpWireField
            :snippet/create $ Map Tag String
            :snippet/update $ Map Tag app.schema/SnippetWireValue
            :snippet/remove String
            :snippet/count-usage String
          :examples $ []
          :schema $ quote EnumDef
        'decode-client-route $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-route (raw)
            let
                m $ edn-expect-map raw
                name $ edn-expect-tag $ edn-req-field m |name
              match name
                :home $ ClientRoute :home
                :create $ ClientRoute :create
                :edit $ ClientRoute :edit $ edn-expect-string (edn-req-field m |data)
                :profile $ ClientRoute :profile $ decode-members-edn (edn-req-field m |data)
                _ $ ClientRoute :unknown raw
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> ClientRoute)
        'decode-client-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-client-store (twig)
            match twig
              (:nil) None
              _ $ let
                  m $ edn-expect-map $ edn-diff/twig-val->edn twig
                  session $ decode-session-edn $ edn-req-field m |session
                  length $ edn-expect-number $ edn-req-field m |reel-length
                  view $ if
                    edn-expect-bool $ edn-req-field m |logged-in?
                    ClientView :authenticated
                      decode-user-view $ edn-req-field m |user
                      decode-client-route $ edn-req-field m |router
                      decode-snippets-edn $ edn-req-field m |snippets
                      edn-expect-number $ edn-req-field m |count
                      edn-expect-string $ edn-req-field m |color
                    ClientView :guest
                Some $ ClientStore :session session :reel-length length :view view
          :examples $ []
          :schema $ quote $ Fn edn-diff/TwigVal
            -> $ Option ClientStore
          :tests $ [] $ %{} 'TestEntry (:name |twig-patch-roundtrip)
            :code $ quote $ let
                session $ app.schema/Session :id 1 :user-id (Some |u1) :nickname None :router
                  app.schema/RouteRequest :name :home :data None :router None :title None
                  , :messages $ {}
                user $ app.schema/User :id |u1 :name |Ada :password |pw :nickname None :avatar None
                snippet $ app.schema/Snippet :id |s1 :title |Hello :content |World :edited-at 100 :copied-times 1
                db $ app.schema/Database :sessions
                  {} $ 1 session
                  , :users
                    {} $ |u1 user
                    , :snippets $ {} (|s1 snippet)
                twig $ app.twig.container/twig-container db session 2
                frame? $ recollect.edn-diff/diff-client-twig None twig
              match frame?
                (:none) (raise "|Expected initial patch frame")
                (:some frame)
                  match (edn:parse frame)
                    (:err detail) (raise detail)
                    (:ok raw-event)
                      match (app.schema/decode-server-event raw-event)
                        (:patch changes)
                          match
                            recollect.edn-diff/try-patch-twig-val (recollect.edn-diff/TwigVal :nil) changes
                            (:err e)
                              raise $ recollect.edn-diff/twig-patch-error-message e
                            (:ok patched)
                              match (app.schema/decode-client-store patched)
                                (:none) (raise "|Expected decoded ClientStore")
                                (:some store)
                                  do
                                    assert= 2 $ :reel-length store
                                    assert= session $ :session store
                                    match (:view store)
                                      (:authenticated uv route snippets cnt _color)
                                        do
                                          assert= |Ada $ :name uv
                                          assert= (app.schema/ClientRoute :home) route
                                          assert=
                                            {} $ |s1 snippet
                                            , snippets
                                          assert= 1 cnt
                                      (:guest) (raise "|Expected authenticated view")
            :tags $ #{} :unit
        'decode-credentials $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-credentials (raw)
            match raw
              (:list items)
                if
                  = 2 $ .len items
                  Credentials :username
                    edn-expect-string $ .unwrap $ .get items 0
                    , :password $ edn-expect-string $ .unwrap (.get items 1)
                  raise "|Expected 2-item credentials list"
              _ $ raise "|Expected credentials list"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Credentials)
        'decode-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-database (raw)
            let
                m $ edn-expect-map raw
                sessions $ match
                  get m $ EdnValue :tag |sessions
                  (:some v) (decode-sessions v)
                  (:none) ({})
                users $ match
                  get m $ EdnValue :tag |users
                  (:some v) (decode-users v)
                  (:none) ({})
                snippets $ match
                  get m $ EdnValue :tag |snippets
                  (:some v) (decode-snippets-edn v)
                  (:none) ({})
              Database :sessions sessions :users users :snippets snippets
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Database)
          :tests $ [] $ %{} 'TestEntry (:name |twig-persist-roundtrip)
            :code $ quote $ let
                user $ app.schema/User :id |u1 :name |Ada :password |pw :nickname (Some |ada) :avatar None
                snippet $ app.schema/Snippet :id |s1 :title |Hello :content |World :edited-at 100 :copied-times 3
                db $ app.schema/Database :sessions ({}) :users
                  {} $ |u1 user
                  , :snippets $ {} (|s1 snippet)
                text $ recollect.edn-diff/format-twig-val $ app.schema/encode-database-twig db
              match (edn:parse text)
                (:ok parsed)
                  assert= db $ app.schema/decode-database parsed
                (:err detail) (raise detail)
            :tags $ #{} :unit
        'decode-members-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-members-edn (raw)
            let
                m $ edn-expect-map raw
              foldl (map-entries m) ({})
                fn (acc entry)
                  hint-fn $ Fn (Map Number String) (MapEntry EdnValue EdnValue)
                    -> $ Map Number String
                  assoc acc
                    edn-expect-number $ :key entry
                    edn-expect-string $ :value entry
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map Number String
        'decode-message-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-message-edn (raw)
            let
                m $ edn-expect-map raw
              Message :id
                edn-expect-string $ edn-req-field m |id
                , :text $ edn-expect-string $ edn-req-field m |text
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Message)
        'decode-messages-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-messages-edn (raw)
            let
                m $ edn-expect-map raw
              foldl (map-entries m) ({})
                fn (acc entry)
                  hint-fn $ Fn (Map String Message) (MapEntry EdnValue EdnValue)
                    -> $ Map String Message
                  assoc acc
                    edn-expect-string $ :key entry
                    decode-message-edn $ :value entry
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map String Message
        'decode-route-request-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-route-request-edn (raw)
            let
                m $ edn-expect-map raw
              RouteRequest :name
                edn-expect-tag $ edn-req-field m |name
                , :data (edn-opt-string m |data) :router None :title $ edn-opt-string m |title
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> RouteRequest)
        'decode-server-event $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-event (raw)
            match raw
              (:list items)
                if
                  = 2 $ .len items
                  match
                    .unwrap $ .get items 0
                    (:tag kind)
                      if (= kind |patch)
                        match
                          .unwrap $ .get items 1
                          (:list raw-ops)
                            match (edn-diff/edn->twig-changes raw-ops)
                              (:ok changes) (ServerEvent :patch changes)
                              (:err detail)
                                raise $ str "|Invalid server patch changes: " detail
                          _ $ raise "|Expected patch changes list"
                        raise $ str "|Unknown server event kind: " kind
                    _ $ raise "|Expected server event tag"
                  raise "|Expected 2-item server event"
              _ $ raise "|Expected server event list"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> ServerEvent)
        'decode-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-server-op (raw)
            match raw
              (:list items)
                if (empty? items) (ServerOp :unknown raw)
                  let
                      head $ .unwrap $ .get items 0
                      op-name $ match head
                        (:tag s) (Some s)
                        (:symbol s) (Some s)
                        _ None
                    match op-name
                      (:none) (ServerOp :unknown raw)
                      (:some name)
                        case name
                          |session/connect $ ServerOp :session/connect
                          |session/disconnect $ ServerOp :session/disconnect
                          |session/remove-message $ let
                              info $ edn-expect-map $ .unwrap (.get items 1)
                            ServerOp :session/remove-message $ edn-expect-string $ edn-req-field info |id
                          |user/log-in $ ServerOp :user/log-in $ decode-credentials
                            .unwrap $ .get items 1
                          |user/sign-up $ ServerOp :user/sign-up $ decode-credentials
                            .unwrap $ .get items 1
                          |user/log-out $ ServerOp :user/log-out
                          |router/change $ ServerOp :router/change $ decode-route-request-edn
                            .unwrap $ .get items 1
                          |snippet/create $ ServerOp :snippet/create $ decode-snippet-draft-edn
                            .unwrap $ .get items 1
                          |snippet/update $ ServerOp :snippet/update $ decode-snippet-edn
                            .unwrap $ .get items 1
                          |snippet/remove $ ServerOp :snippet/remove $ edn-expect-string
                            .unwrap $ .get items 1
                          |snippet/count-usage $ ServerOp :snippet/count-usage $ edn-expect-string
                            .unwrap $ .get items 1
                          |reel/reset $ ServerOp :reel/reset
                          |reel/merge $ ServerOp :reel/merge
                          |effect/persist $ ServerOp :effect/persist
                          name $ ServerOp :unknown raw
              _ $ ServerOp :unknown raw
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> ServerOp)
          :tests $ []
            %{} 'TestEntry (:name |typed-op-wire-roundtrip)
              :code $ quote $ let
                  snippet $ app.schema/Snippet :id |a :title |t :content |c :edited-at 1 :copied-times 2
                  snippet-decoded $ app.schema/parse-server-op $ format-cirru-edn
                    app.schema/op-to-wire $ app.schema/Op :snippet/update snippet
                  draft $ app.schema/SnippetDraft :title |t :content |c
                  draft-decoded $ app.schema/parse-server-op $ format-cirru-edn
                    app.schema/op-to-wire $ app.schema/Op :snippet/create draft
                  route $ app.schema/RouteRequest :name :edit :data (Some |a) :router None :title None
                  route-decoded $ app.schema/parse-server-op $ format-cirru-edn
                    app.schema/op-to-wire $ app.schema/Op :router/change route
                assert= (app.schema/ServerOp :snippet/update snippet) snippet-decoded
                assert= (app.schema/ServerOp :snippet/create draft) draft-decoded
                assert= (app.schema/ServerOp :router/change route) route-decoded
              :tags $ #{} :unit
            %{} 'TestEntry (:name |message-removal-wire-roundtrip)
              :code $ quote $ assert= (app.schema/ServerOp :session/remove-message |sample-id)
                app.schema/parse-server-op $ format-cirru-edn $ app.schema/op-to-wire (app.schema/Op :session/remove-message |sample-id)
              :tags $ #{} :unit
        'decode-session-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-session-edn (raw)
            let
                m $ edn-expect-map raw
              Session :id
                edn-expect-number $ edn-req-field m |id
                , :user-id (edn-opt-string m |user-id) :nickname (edn-opt-string m |nickname) :router
                  decode-route-request-edn $ edn-req-field m |router
                  , :messages $ decode-messages-edn $ edn-req-field m |messages
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Session)
        'decode-sessions $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-sessions (raw)
            let
                m $ edn-expect-map raw
              foldl (map-entries m) ({})
                fn (acc entry)
                  hint-fn $ Fn (Map Number Session) (MapEntry EdnValue EdnValue)
                    -> $ Map Number Session
                  assoc acc
                    edn-expect-number $ :key entry
                    decode-session-edn $ :value entry
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map Number Session
        'decode-snippet-draft-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-snippet-draft-edn (raw)
            let
                m $ edn-expect-map raw
              SnippetDraft :title
                edn-expect-string $ edn-req-field m |title
                , :content $ edn-expect-string $ edn-req-field m |content
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> SnippetDraft)
        'decode-snippet-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-snippet-edn (raw)
            let
                m $ edn-expect-map raw
              Snippet :id
                edn-expect-string $ edn-req-field m |id
                , :title
                  edn-expect-string $ edn-req-field m |title
                  , :content
                    edn-expect-string $ edn-req-field m |content
                    , :edited-at
                      edn-expect-number $ edn-req-field m |edited-at
                      , :copied-times $ edn-expect-number $ edn-req-field m |copied-times
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Snippet)
        'decode-snippets-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-snippets-edn (raw)
            let
                m $ edn-expect-map raw
              foldl (map-entries m) ({})
                fn (acc entry)
                  hint-fn $ Fn (Map String Snippet) (MapEntry EdnValue EdnValue)
                    -> $ Map String Snippet
                  assoc acc
                    edn-expect-string $ :key entry
                    decode-snippet-edn $ :value entry
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map String Snippet
        'decode-user-edn $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-user-edn (raw)
            let
                m $ edn-expect-map raw
              User :id
                edn-expect-string $ edn-req-field m |id
                , :name
                  edn-expect-string $ edn-req-field m |name
                  , :password
                    edn-expect-string $ edn-req-field m |password
                    , :nickname (edn-opt-string m |nickname) :avatar $ edn-opt-string m |avatar
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> User)
        'decode-user-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-user-view (raw)
            let
                m $ edn-expect-map raw
              UserView :id
                edn-expect-string $ edn-req-field m |id
                , :name
                  edn-expect-string $ edn-req-field m |name
                  , :nickname (edn-opt-string m |nickname) :avatar $ edn-opt-string m |avatar
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> UserView)
        'decode-users $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-users (raw)
            let
                m $ edn-expect-map raw
              foldl (map-entries m) ({})
                fn (acc entry)
                  hint-fn $ Fn (Map String User) (MapEntry EdnValue EdnValue)
                    -> $ Map String User
                  assoc acc
                    edn-expect-string $ :key entry
                    decode-user-edn $ :value entry
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map String User
        'edn-expect-bool $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-expect-bool (v)
            match v
              (:bool b) b
              _ $ raise "|Expected EDN bool"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Bool)
        'edn-expect-map $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-expect-map (v)
            match v
              (:map m) m
              _ $ raise "|Expected EDN map"
          :examples $ []
          :schema $ quote $ Fn EdnValue
            -> $ Map EdnValue EdnValue
        'edn-expect-number $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-expect-number (v)
            match v
              (:number n) n
              _ $ raise "|Expected EDN number"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Number)
        'edn-expect-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-expect-string (v)
            match v
              (:string s) s
              _ $ raise "|Expected EDN string"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> String)
        'edn-expect-tag $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-expect-tag (v)
            match v
              (:tag s) (to-tag s)
              _ $ raise "|Expected EDN tag"
          :examples $ []
          :schema $ quote $ Fn EdnValue (-> Tag)
        'edn-opt-string $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-opt-string (m k)
            match
              get m $ EdnValue :tag k
              (:none) None
              (:some v)
                match v
                  (:nil) None
                  (:string s) (Some s)
                  _ $ raise $ str "|Expected optional string for field: :" k
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String
            -> $ Option String
        'edn-req-field $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn edn-req-field (m k)
            match
              get m $ EdnValue :tag k
              (:some v) v
              (:none)
                raise $ str "|Missing required field: :" k
          :examples $ []
          :schema $ quote $ Fn (Map EdnValue EdnValue) String (-> EdnValue)
        'empty-database $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def empty-database
            Database :sessions ({}) :users ({}) :snippets $ {}
          :examples $ []
          :schema $ quote Database
        'encode-database-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-database-twig (db)
            edn-diff/TwigVal :map $ []
              twig-tag-entry |users $ edn-diff/TwigVal :map $ ->
                map-entries $ :users db
                .map $ fn (entry)
                  hint-fn $ Fn (MapEntry String User) (-> edn-diff/TwigEntry)
                  edn-diff/TwigEntry :key
                    edn-diff/TwigKey :string $ :key entry
                    , :val $ encode-user-twig $ :value entry
              twig-tag-entry |sessions $ edn-diff/TwigVal :map $ ->
                map-entries $ :sessions db
                .map $ fn (entry)
                  hint-fn $ Fn (MapEntry Number Session) (-> edn-diff/TwigEntry)
                  edn-diff/TwigEntry :key
                    edn-diff/TwigKey :number $ :key entry
                    , :val $ encode-session-twig $ :value entry
              twig-tag-entry |snippets $ encode-snippets-twig $ :snippets db
          :examples $ []
          :schema $ quote $ Fn Database (-> edn-diff/TwigVal)
        'encode-messages-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-messages-twig (messages)
            edn-diff/TwigVal :map $ -> (map-entries messages)
              .map $ fn (entry)
                hint-fn $ Fn (MapEntry String Message) (-> edn-diff/TwigEntry)
                let
                    msg $ :value entry
                  edn-diff/TwigEntry :key
                    edn-diff/TwigKey :string $ :key entry
                    , :val $ edn-diff/TwigVal :map $ []
                      twig-tag-entry |id $ edn-diff/TwigVal :string $ :id msg
                      twig-tag-entry |text $ edn-diff/TwigVal :string $ :text msg
          :examples $ []
          :schema $ quote $ Fn (Map String Message) (-> edn-diff/TwigVal)
        'encode-route-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-route-twig (route)
            let
                base $ []
                  twig-tag-entry |name $ edn-diff/TwigVal :tag $ to-string (:name route)
                  twig-tag-entry |data $ edn-diff/twig-opt-str $ :data route
                  twig-tag-entry |router $ edn-diff/TwigVal :nil
              edn-diff/TwigVal :map $ match (:title route)
                (:none) base
                (:some title)
                  .append base $ twig-tag-entry |title $ edn-diff/TwigVal :string title
          :examples $ []
          :schema $ quote $ Fn RouteRequest (-> edn-diff/TwigVal)
        'encode-session-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-session-twig (session)
            edn-diff/TwigVal :map $ []
              twig-tag-entry |id $ edn-diff/TwigVal :number $ :id session
              twig-tag-entry |user-id $ edn-diff/twig-opt-str $ :user-id session
              twig-tag-entry |nickname $ edn-diff/twig-opt-str $ :nickname session
              twig-tag-entry |router $ encode-route-twig $ :router session
              twig-tag-entry |messages $ encode-messages-twig $ :messages session
          :examples $ []
          :schema $ quote $ Fn Session (-> edn-diff/TwigVal)
        'encode-snippet-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-snippet-twig (snippet)
            edn-diff/TwigVal :map $ []
              twig-tag-entry |id $ edn-diff/TwigVal :string $ :id snippet
              twig-tag-entry |title $ edn-diff/TwigVal :string $ :title snippet
              twig-tag-entry |content $ edn-diff/TwigVal :string $ :content snippet
              twig-tag-entry |edited-at $ edn-diff/TwigVal :number $ :edited-at snippet
              twig-tag-entry |copied-times $ edn-diff/TwigVal :number $ :copied-times snippet
          :examples $ []
          :schema $ quote $ Fn Snippet (-> edn-diff/TwigVal)
        'encode-snippets-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-snippets-twig (snippets)
            edn-diff/TwigVal :map $ -> (map-entries snippets)
              .map $ fn (entry)
                hint-fn $ Fn (MapEntry String Snippet) (-> edn-diff/TwigEntry)
                edn-diff/TwigEntry :key
                  edn-diff/TwigKey :string $ :key entry
                  , :val $ encode-snippet-twig $ :value entry
          :examples $ []
          :schema $ quote $ Fn (Map String Snippet) (-> edn-diff/TwigVal)
        'encode-user-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-user-twig (user)
            edn-diff/TwigVal :map $ []
              twig-tag-entry |id $ edn-diff/TwigVal :string $ :id user
              twig-tag-entry |name $ edn-diff/TwigVal :string $ :name user
              twig-tag-entry |password $ edn-diff/TwigVal :string $ :password user
              twig-tag-entry |nickname $ edn-diff/twig-opt-str $ :nickname user
              twig-tag-entry |avatar $ edn-diff/twig-opt-str $ :avatar user
          :examples $ []
          :schema $ quote $ Fn User (-> edn-diff/TwigVal)
        'encode-user-view-twig $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn encode-user-view-twig (user)
            edn-diff/TwigVal :map $ []
              twig-tag-entry |id $ edn-diff/TwigVal :string $ :id user
              twig-tag-entry |name $ edn-diff/TwigVal :string $ :name user
              twig-tag-entry |nickname $ edn-diff/twig-opt-str $ :nickname user
              twig-tag-entry |avatar $ edn-diff/twig-opt-str $ :avatar user
          :examples $ []
          :schema $ quote $ Fn User (-> edn-diff/TwigVal)
        'messages-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn messages-to-wire (messages)
            filter-map-kv messages $ fn (id message)
              MapEntryDecision :keep id $ {}
                :id $ :id message
                :text $ :text message
          :examples $ []
          :schema $ quote $ Fn (Map String Message)
            -> $ Map String $ Map Tag String
          :tests $ [] $ %{} 'TestEntry (:name |preserves-wire-fields)
            :code $ quote $ assert=
              {} $ |key $ {} (:id |id) (:text "|消息🐈")
              messages-to-wire $ {} $ |key (Message :id |id :text "|消息🐈")
        'op-to-wire $ %{} 'CodeEntry
          :doc "|Wire adapter for remote operations: converts typed remote payloads to the legacy anonymous-enum map shape so the server keeps decoding the same text protocol."
          :code $ quote $ defn op-to-wire (op)
            match op
              (:router/change route)
                let
                    base $ assert-type
                      {} $ :name $ :name route
                      Map Tag OpWireField
                  WireOp :router/change $ match (:data route)
                    (:some value) (assoc base :data value)
                    (:none) base
              (:snippet/create draft)
                WireOp :snippet/create $ {}
                  :title $ :title draft
                  :content $ :content draft
              (:snippet/update snippet)
                WireOp :snippet/update $ snippet-to-wire snippet
              (:session/remove-message id)
                WireOp :session/remove-message $ {} $ :id id
              (:user/sign-up credentials)
                WireOp :user/sign-up $ [] (:username credentials) (:password credentials)
              (:user/log-in credentials)
                WireOp :user/log-in $ [] (:username credentials) (:password credentials)
              (:user/log-out) (WireOp :user/log-out)
              (:snippet/remove id) (WireOp :snippet/remove id)
              (:snippet/count-usage id) (WireOp :snippet/count-usage id)
              (:states _cursor _state) (raise "|Local :states op cannot be sent over wire")
              (:effect/connect)
                raise "|Local :effect/connect op cannot be sent over wire"
          :examples $ []
          :schema $ quote $ Fn Op (-> WireOp)
        'parse-server-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-server-op (raw)
            let
                trimmed $ trim raw
                normalized $ cond
                    starts-with? trimmed "|%:: 'ServerOp "
                    str "|[] " $ .slice trimmed 14
                  (starts-with? trimmed "|%:: 'WireOp ")
                    str "|[] " $ .slice trimmed 12
                  (starts-with? trimmed "|%:: 'Op ")
                    str "|[] " $ .slice trimmed 8
                  (starts-with? trimmed "|:: ")
                    str "|[] " $ .slice trimmed 3
                  true trimmed
              match (edn:parse normalized)
                (:ok value) (decode-server-op value)
                (:err detail)
                  raise $ str "|Failed to parse server op: " detail
          :examples $ []
          :schema $ quote $ Fn String (-> ServerOp)
        'snippet-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn snippet-to-wire (snippet)
            {}
              :id $ :id snippet
              :title $ :title snippet
              :content $ :content snippet
              :edited-at $ :edited-at snippet
              :copied-times $ :copied-times snippet
          :examples $ []
          :schema $ quote $ Fn Snippet
            -> $ Map Tag SnippetWireValue
        'snippets-to-wire $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn snippets-to-wire (snippets)
            filter-map-kv snippets $ fn (id snippet)
              MapEntryDecision :keep id $ snippet-to-wire snippet
          :examples $ []
          :schema $ quote $ Fn (Map String Snippet)
            -> $ Map String $ Map Tag SnippetWireValue
          :tests $ [] $ %{} 'TestEntry (:name |preserves-wire-fields)
            :code $ quote $ assert=
              {} $ |key $ {} (:id |id) (:title "|片段") (:content "|代码🐈") (:edited-at 99) (:copied-times 3)
              snippets-to-wire $ {} $ |key
                Snippet :id |id :title "|片段" :content "|代码🐈" :edited-at 99 :copied-times 3
        'twig-tag-entry $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-tag-entry (k v)
            edn-diff/TwigEntry :key (edn-diff/TwigKey :tag k) :val v
          :examples $ []
          :schema $ quote $ Fn String edn-diff/TwigVal (-> edn-diff/TwigEntry)
        'without-nil-fields $ %{} 'CodeEntry
          :doc "|Legacy wire/storage adapter only: remove named nil optional fields before typed decoding. Do not change persisted or transmitted Map representations."
          :code $ quote $ defn without-nil-fields (raw fields)
            foldl fields raw $ fn (result field)
              match (get result field)
                (:some value)
                  if
                    .none? $ nil->option value
                    dissoc result field
                    , result
                (:none) result
          :examples $ []
          :schema $ quote $ Fn (Map K V) (List K)
            -> $ Map K V
            :generics K V
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
          :require $ recollect.edn-diff :as edn-diff
    'app.server $ %{} 'FileEntry
      :defs $ {}
        '*client-caches $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *client-caches ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number edn-diff/TwigVal)
        '*initial-db $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *initial-db
            if
              path-exists? $ dbg storage-file
              do (println "|Found local EDN data")
                match
                  edn:parse $ read-file storage-file
                  (:ok value) (schema/decode-database value)
                  (:err detail)
                    raise $ str "|Failed to parse storage file: " detail
              do (println "|Found no data") schema/empty-database
          :examples $ []
          :schema $ quote $ Ref schema/Database
        '*pending-stores $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *pending-stores ({})
          :examples $ []
          :schema $ quote $ Ref (Map Number edn-diff/TwigVal)
        '*reader-reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reader-reel @*reel
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState schema/Database)
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel
            %{} cumulo-reel.core/ReelState (:base @*initial-db) (:db @*initial-db)
              :records $ []
              :merged? false
          :examples $ []
          :schema $ quote $ Ref (cumulo-reel.core/ReelState schema/Database)
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op sid)
            let
                op-id $ generate-id!
                op-time $ get-timestamp $ get-time!
              when config/dev? $ println |Dispatch! op sid
              match op
                (:effect/persist) (persist-db!)
                _ $ reset! *reel $ reel-reducer @*reel updater op sid op-id op-time config/dev?
              , &unit
          :examples $ []
          :schema $ quote $ Fn schema/ServerOp Number (-> Unit) (:features :io :js-ffi :state)
        'flush-pending! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn flush-pending! ()
            foldl (map-entries @*pending-stores) &unit $ fn (_unit entry)
              let
                  sid $ :key entry
                  new-store $ :value entry
                match
                  edn-diff/diff-client-twig (get @*client-caches sid) new-store
                  (:none)
                    reset! *pending-stores $ dissoc @*pending-stores sid
                  (:some frame)
                    match (wss-send! sid frame)
                      (:accepted)
                        do
                          reset! *client-caches $ assoc @*client-caches sid new-store
                          reset! *pending-stores $ dissoc @*pending-stores sid
                      (:backpressured) &unit
                      (:closed)
                        do
                          reset! *client-caches $ dissoc @*client-caches sid
                          reset! *pending-stores $ dissoc @*pending-stores sid
                      (:too-large)
                        do
                          eprintln "|Patch exceeds WebSocket message limit for client:" sid
                          reset! *pending-stores $ dissoc @*pending-stores sid
                , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'get-backup-path! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn get-backup-path! ()
            let
                now $ extract-time $ get-time!
              join-path calcit-dirname |backups
                match (get now :month)
                  (:some date-part) (str date-part)
                  (:none) |
                match (get now :day)
                  (:some date-part) (str date-part |-snapshot.cirru)
                  (:none) |-snapshot.cirru
          :examples $ []
          :schema $ quote $ Fn (-> String)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! ()
            println "|Running mode:" $ if config/dev? |dev |release
            let
                p? $ get-env |port
                port $ match p?
                  (:none) (:port config/site)
                  (:some raw)
                    match (parse-float raw)
                      (:ok number) number
                      (:err problem)
                        raise $ str |Invalid-port: problem
              run-server! port
              println $ str "|Server started on port:" port
            ; "|init it before doing multi-threading"
            identity @*reader-reel
            set-interval! 200 $ fn () $ render-loop!
            set-interval! 600000 $ fn () $ persist-db!
            on-control-c on-exit!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'on-exit! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-exit! () (persist-db!) (quit! 0)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'persist-db! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-db! ()
            let
                file-content $ edn-diff/format-twig-val $ schema/encode-database-twig
                  assoc (:db @*reel) :sessions $ {}
                storage-path storage-file
                backup-path $ get-backup-path!
              check-write-file! storage-path file-content
              check-write-file! backup-path file-content
              , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (println "|Code updated.")
            when (not config/dev?) (raise "|reloading only happens in dev mode")
            reset! *reel $ refresh-reel @*reel @*initial-db $ fn (db op sid id time)
              hint-fn $ Fn schema/Database EdnValue EdnValue EdnValue EdnValue $ -> schema/Database
              let
                  typed-op $ match op
                    (:string raw) (schema/parse-server-op raw)
                    _ $ schema/decode-server-op op
                  typed-sid $ schema/edn-expect-number sid
                  typed-id $ schema/edn-expect-string id
                  typed-time $ schema/edn-expect-number time
                updater db typed-op typed-sid typed-id typed-time
            reset! *reader-reel @*reel
            sync-clients! @*reader-reel
            flush-pending!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-loop! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-loop! ()
            when
              not $ identical? @*reader-reel @*reel
              reset! *reader-reel @*reel
              sync-clients! @*reader-reel
            flush-pending!
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'run-server! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn run-server! (port)
            wss-serve!
              {} $ :port port
              fn (data)
                match data
                  (:connect sid)
                    do
                      dispatch! (schema/ServerOp :session/connect) sid
                      println "|New client."
                  (:message sid msg)
                    dispatch! (schema/parse-server-op msg) sid
                  (:disconnect sid)
                    do
                      dispatch! (schema/ServerOp :session/disconnect) sid
                      reset! *client-caches $ dissoc @*client-caches sid
                      reset! *pending-stores $ dissoc @*pending-stores sid
                      println "|Client closed!"
                  (:blob _sid _buffer) (println "|Ignoring binary message.")
                , &unit
          :examples $ []
          :schema $ quote $ Fn Number (-> FfiTask) (:features :io :js-ffi :state)
        'storage-file $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def storage-file
            if (empty? calcit-dirname)
              str calcit-dirname $ :storage-file config/site
              str calcit-dirname |/ $ :storage-file config/site
          :examples $ []
          :schema $ quote String
        'sync-clients! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sync-clients! (reel)
            let
                reel-length $ .len $ :records reel
              foldl
                map-entries $ :sessions $ :db reel
                , &unit $ fn (_unit entry)
                  let
                      store $ twig-container (:db reel) (:value entry) reel-length
                    reset! *pending-stores $ assoc @*pending-stores (:key entry) store
                    , &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (cumulo-reel.core/ReelState schema/Database) (-> Unit) (:features :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.server
          :require (app.schema :as schema)
            app.updater :refer $ updater
            cumulo-reel.core :refer $ reel-reducer refresh-reel reel-schema
            app.config :as config
            app.twig.container :refer $ twig-container
            wss.core :refer $ wss-serve! wss-send! wss-each!
            app.$meta :refer $ calcit-dirname
            calcit.std.fs :refer $ path-exists? check-write-file!
            calcit.std.date :refer $ Date get-time! get-timestamp extract-time
            calcit.std.path :refer $ join-path
            calcit.std.time :refer $ set-interval!
            recollect.edn-diff :as edn-diff
    'app.style $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def button
            merge ui/button $ {}
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'input $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def input
            merge ui/input $ {} $ :width 400
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'link $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def link
            {} (:text-decoration :underline) (:cursor :pointer)
              :color $ hsl 240 80 80
              :font-family ui/font-fancy
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
        'merge-styles $ %{} 'CodeEntry
          :doc "|Combines heterogeneous Respo style maps at the rendering boundary."
          :code $ quote $ defn merge-styles (x0 & xs) (reduce xs x0 &merge)
          :examples $ []
          :schema $ quote $ Fn (Map Tag V)
            & $ Map Tag V
            -> $ Map Tag V
            :generics V
        'textarea $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def textarea (merge ui/textarea)
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.style
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
    'app.twig.container $ %{} 'FileEntry
      :defs $ {}
        'twig-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-container (db session reel-length)
            let
                user-id $ :user-id session
                route $ :router session
                base-entries $ []
                  schema/twig-tag-entry |session $ schema/encode-session-twig session
                  schema/twig-tag-entry |reel-length $ edn-diff/TwigVal :number reel-length
              match user-id
                (:none)
                  edn-diff/TwigVal :map $ .append base-entries $ schema/twig-tag-entry |logged-in? (edn-diff/TwigVal :bool false)
                (:some uid)
                  let
                      user $ .unwrap $ get (:users db) uid
                      route-data $ match (:name route)
                        :home $ edn-diff/TwigVal :map $ []
                        :edit $ edn-diff/twig-opt-str $ :data route
                        :profile $ edn-diff/TwigVal :map $ ->
                          map-entries $ twig-members (:sessions db) (:users db)
                          .map $ fn (entry)
                            hint-fn $ Fn (MapEntry Number String) (-> edn-diff/TwigEntry)
                            edn-diff/TwigEntry :key
                              edn-diff/TwigKey :number $ :key entry
                              , :val $ edn-diff/TwigVal :string $ :value entry
                        _ $ edn-diff/TwigVal :map $ []
                      router-base $ []
                        schema/twig-tag-entry |name $ edn-diff/TwigVal :tag $ to-string (:name route)
                        schema/twig-tag-entry |data route-data
                        schema/twig-tag-entry |router $ edn-diff/TwigVal :nil
                      wire-router $ edn-diff/TwigVal :map $ match (:title route)
                        (:none) router-base
                        (:some title)
                          .append router-base $ schema/twig-tag-entry |title $ edn-diff/TwigVal :string title
                    edn-diff/TwigVal :map $ concat base-entries $ []
                      schema/twig-tag-entry |logged-in? $ edn-diff/TwigVal :bool true
                      schema/twig-tag-entry |user $ twig-user user
                      schema/twig-tag-entry |router wire-router
                      schema/twig-tag-entry |snippets $ schema/encode-snippets-twig $ :snippets db
                      schema/twig-tag-entry |count $ edn-diff/TwigVal :number $ count (:sessions db)
                      schema/twig-tag-entry |color $ edn-diff/TwigVal :string $ rand-hex-color!
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Session Number (-> edn-diff/TwigVal)
        'twig-members $ %{} 'CodeEntry
          :doc "|Map session ids to concrete display names. Keep an empty name for guests or sessions whose user is absent; never expose an Option or list where the profile expects a name map."
          :code $ quote $ defn twig-members (sessions users)
            filter-map-kv sessions $ fn (sid session)
              let
                  username $ match (:user-id session)
                    (:none) |
                    (:some uid)
                      match (get users uid)
                        (:none) |
                        (:some user) (:name user)
                MapEntryDecision :keep sid username
          :examples $ []
          :schema $ quote $ Fn (Map Number schema/Session) (Map String schema/User)
            -> $ Map Number String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.container
          :require
            app.twig.user :refer $ twig-user
            calcit.std.rand :refer $ rand-hex-color!
            recollect.edn-diff :as edn-diff
            app.schema :as schema
    'app.twig.user $ %{} 'FileEntry
      :defs $ {} $ 'twig-user
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn twig-user (user) (schema/encode-user-view-twig user)
          :examples $ []
          :schema $ quote $ Fn schema/User (-> edn-diff/TwigVal)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.twig.user
          :require (recollect.edn-diff :as edn-diff) (app.schema :as schema)
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (db op sid op-id op-time)
            match op
              (:session/connect) (session/connect db sid op-id op-time)
              (:session/disconnect) (session/disconnect db sid op-id op-time)
              (:session/remove-message op-data) (session/remove-message db op-data sid op-id op-time)
              (:user/log-in op-data) (user/log-in db op-data sid op-id op-time)
              (:user/sign-up op-data) (user/sign-up db op-data sid op-id op-time)
              (:user/log-out) (user/log-out db sid op-id op-time)
              (:router/change op-data) (router/change db op-data sid op-id op-time)
              (:snippet/create op-data) (snippet/create-one db op-data sid op-id op-time)
              (:snippet/update op-data) (snippet/update-one db op-data sid op-id op-time)
              (:snippet/remove op-data) (snippet/remove-one db op-data sid op-id op-time)
              (:snippet/count-usage op-data) (snippet/count-usage db op-data sid op-id op-time)
              _ $ do (eprintln "|Unknown op:" op) db
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/ServerOp Number String Number (-> schema/Database) (:features :io :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require (app.updater.session :as session) (app.updater.user :as user) (app.updater.router :as router) (app.updater.snippet :as snippet) (app.schema :as schema)
            respo-message.updater :refer $ update-messages
    'app.updater.router $ %{} 'FileEntry
      :defs $ {} $ 'change
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn change (db route sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with session $ :router route
          :examples $ []
          :schema $ quote $ Fn app.schema/Database app.schema/RouteRequest Number String Number (-> app.schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.router
    'app.updater.session $ %{} 'FileEntry
      :defs $ {}
        'connect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn connect (db sid op-id op-time)
            let
                session $ app.schema/Session :id sid :user-id None :nickname None :router
                  app.schema/RouteRequest :name :home :data None :router None :title None
                  , :messages $ {}
              struct-with db $ :sessions $ assoc (:sessions db) sid session
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'disconnect $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn disconnect (db sid op-id op-time)
            struct-with db $ :sessions $ dissoc (:sessions db) sid
          :examples $ []
          :schema $ quote $ Fn schema/Database Number String Number (-> schema/Database)
        'remove-message $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-message (db id sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with session $ :messages $ dissoc (:messages session) id
          :examples $ []
          :schema $ quote $ Fn schema/Database String Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.session
          :require $ app.schema :as schema
    'app.updater.snippet $ %{} 'FileEntry
      :defs $ {}
        'count-usage $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn count-usage (db id sid op-id op-time)
            match
              get (:snippets db) id
              (:none) db
              (:some snippet)
                struct-with db $ :snippets $ assoc (:snippets db) id
                  struct-with snippet $ :copied-times $ inc (:copied-times snippet)
          :examples $ []
          :schema $ quote $ Fn schema/Database String Number String Number (-> schema/Database)
          :tests $ []
            %{} 'TestEntry
              :name |increments-count-without-changing-content-or-edit-time
              :code $ quote $ let
                  snippet-a $ app.schema/Snippet :id |a :title "|第一条" :content "|正文🐈" :edited-at 7 :copied-times 0
                  snippet-b $ app.schema/Snippet :id |b :title "|第二条" :content "|保留" :edited-at 8 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|a snippet-a) (|b snippet-b)
                assert=
                  struct-with db $ :snippets $ {}
                    |a $ struct-with snippet-a $ :copied-times 1
                    |b snippet-b
                  count-usage db |a 42 |op 99
              :tags $ #{} :snippet :unit
            %{} 'TestEntry (:name |missing-snippet-keeps-database)
              :code $ quote $ let
                  snippet-a $ app.schema/Snippet :id |a :title "|第一条" :content "|正文🐈" :edited-at 7 :copied-times 0
                  snippet-b $ app.schema/Snippet :id |b :title "|第二条" :content "|保留" :edited-at 8 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|a snippet-a) (|b snippet-b)
                assert= db $ count-usage db |missing 42 |op 99
              :tags $ #{} :snippet :unit
        'create-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn create-one (db draft sid op-id op-time)
            struct-with db $ :snippets $ assoc (:snippets db) op-id
              app.schema/Snippet :id op-id :title (:title draft) :content (:content draft) :edited-at op-time :copied-times 0
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/SnippetDraft Number String Number (-> schema/Database)
          :tests $ []
            %{} 'TestEntry
              :name |adds-typed-unicode-snippet-without-changing-existing-data
              :code $ quote $ let
                  previous $ app.schema/Snippet :id |old :title "|原有" :content "|保留" :edited-at 7 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|old previous)
                  draft $ app.schema/SnippetDraft :title "|新建" :content "|代码🐈"
                  created $ app.schema/Snippet :id |new :title "|新建" :content "|代码🐈" :edited-at 99 :copied-times 0
                assert=
                  struct-with db $ :snippets $ {} (|old previous) (|new created)
                  create-one db draft 42 |new 99
              :tags $ #{} :snippet :unit
            %{} 'TestEntry (:name |existing-id-retains-replacement-semantics)
              :code $ quote $ let
                  previous $ app.schema/Snippet :id |same :title "|旧" :content "|旧代码" :edited-at 7 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|same previous)
                  draft $ app.schema/SnippetDraft :title "|新" :content "|新代码"
                  created $ app.schema/Snippet :id |same :title "|新" :content "|新代码" :edited-at 99 :copied-times 0
                assert=
                  struct-with db $ :snippets $ {} (|same created)
                  create-one db draft 42 |same 99
              :tags $ #{} :snippet :unit
        'remove-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn remove-one (db id sid op-id op-time)
            struct-with db $ :snippets $ dissoc (:snippets db) id
          :examples $ []
          :schema $ quote $ Fn schema/Database String Number String Number (-> schema/Database)
          :tests $ []
            %{} 'TestEntry (:name |removes-only-target-snippet)
              :code $ quote $ let
                  snippet-a $ app.schema/Snippet :id |a :title "|第一条" :content "|正文🐈" :edited-at 7 :copied-times 0
                  snippet-b $ app.schema/Snippet :id |b :title "|第二条" :content "|保留" :edited-at 8 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|a snippet-a) (|b snippet-b)
                assert=
                  struct-with db $ :snippets $ {} (|b snippet-b)
                  remove-one db |a 42 |op 99
              :tags $ #{} :snippet :unit
            %{} 'TestEntry (:name |missing-snippet-keeps-database)
              :code $ quote $ let
                  snippet-a $ app.schema/Snippet :id |a :title "|第一条" :content "|正文🐈" :edited-at 7 :copied-times 0
                  snippet-b $ app.schema/Snippet :id |b :title "|第二条" :content "|保留" :edited-at 8 :copied-times 3
                  db $ app.schema/Database :sessions ({}) :users ({}) :snippets $ {} (|a snippet-a) (|b snippet-b)
                assert= db $ remove-one db |missing 42 |op 99
              :tags $ #{} :snippet :unit
        'update-one $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn update-one (db snippet sid op-id op-time)
            struct-with db $ :snippets $ assoc (:snippets db) (:id snippet)
              struct-with snippet $ :edited-at op-time
          :examples $ []
          :schema $ quote $ Fn schema/Database schema/Snippet Number String Number (-> schema/Database)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.snippet
          :require $ app.schema :as schema
    'app.updater.user $ %{} 'FileEntry
      :defs $ {}
        'log-in $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-in (db credentials sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                let
                    maybe-user $ find
                      map-entries $ :users db
                      fn (entry)
                        = (:username credentials)
                          :name $ :value entry
                    next-session $ match maybe-user
                      (:none)
                        notify session op-id $ str "|No user named: " $ :username credentials
                      (:some entry)
                        let
                            user $ :value entry
                          if
                            =
                              md5 $ :password credentials
                              :password user
                            struct-with session $ :user-id $ Some (:id user)
                            notify session op-id $ str "|Wrong password for " $ :username credentials
                  struct-with db $ :sessions $ assoc (:sessions db) sid next-session
          :examples $ []
          :schema $ quote $ Fn app.schema/Database app.schema/Credentials Number String Number (-> app.schema/Database) (:features :js-ffi)
        'log-out $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn log-out (db sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                struct-with db $ :sessions $ assoc (:sessions db) sid
                  struct-with session $ :user-id None
          :examples $ []
          :schema $ quote $ Fn app.schema/Database Number String Number (-> app.schema/Database)
        'notify $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn notify (session id text)
            struct-with session $ :messages $ assoc (:messages session) id (app.schema/Message :id id :text text)
          :examples $ []
          :schema $ quote $ Fn app.schema/Session String String (-> app.schema/Session)
          :tests $ []
            %{} 'TestEntry
              :name |adds-message-and-preserves-numeric-session-and-route
              :code $ quote $ let
                  route $ app.schema/RouteRequest :name :home :data None :router None :title None
                  previous $ app.schema/Message :id |old :text "|保留"
                  session $ app.schema/Session :id 42 :user-id None :nickname None :router route :messages $ {} (|old previous)
                  added $ app.schema/Message :id |new :text "|你好🐈"
                assert=
                  struct-with session $ :messages $ {} (|old previous) (|new added)
                  notify session |new "|你好🐈"
              :tags $ #{} :message :unit
            %{} 'TestEntry
              :name |existing-message-id-retains-replacement-semantics
              :code $ quote $ let
                  route $ app.schema/RouteRequest :name :home :data None :router None :title None
                  previous $ app.schema/Message :id |same :text "|旧消息"
                  session $ app.schema/Session :id 42 :user-id (Some |user) :nickname (Some "|昵称") :router route :messages $ {} (|same previous)
                  added $ app.schema/Message :id |same :text "|新消息"
                assert=
                  struct-with session $ :messages $ {} (|same added)
                  notify session |same "|新消息"
              :tags $ #{} :message :unit
        'sign-up $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn sign-up (db credentials sid op-id op-time)
            match
              get (:sessions db) sid
              (:none) db
              (:some session)
                let
                    maybe-user $ find
                      map-entries $ :users db
                      fn (entry)
                        = (:username credentials)
                          :name $ :value entry
                  match maybe-user
                    (:some _entry)
                      struct-with db $ :sessions $ assoc (:sessions db) sid
                        notify session op-id $ str "|Name is taken: " $ :username credentials
                    (:none)
                      let
                          user $ app.schema/User :id op-id :name (:username credentials) :password
                            md5 $ :password credentials
                            , :nickname
                              Some $ :username credentials
                              , :avatar None
                        struct-with db
                          :users $ assoc (:users db) op-id user
                          :sessions $ assoc (:sessions db) sid $ struct-with session
                            :user-id $ Some op-id
          :examples $ []
          :schema $ quote $ Fn app.schema/Database app.schema/Credentials Number String Number (-> app.schema/Database) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater.user
          :require $ calcit.std.hash :refer $ md5
