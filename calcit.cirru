
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.types/Op
  :files $ {}
    'app.comp.answer $ %{} 'FileEntry
      :defs $ {}
        'comp-answer $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-answer (blocks)
            div
              {} $ :class-name |markdown
              render-blocks blocks
          :schema $ quote $ Fn (List JsObject) (-> respo.schema/Component) (:features :js-ffi) (:open :decode)
        'comp-lego-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-lego-card (blocks)
            div
              {} $ :class-name |metric
              comp-card false $ create-list-element :div
                {} $ :class-name |legoStack
                -> blocks $ map-indexed $ fn (idx blk)
                  [] idx $ render-lego-block blk
          :schema $ quote $ Fn (List JsObject) (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
        'render-block $ %{} 'CodeEntry
          :code $ quote $ defn render-block (blk)
            let
                t $ s-get blk |type
              cond
                  = t |heading
                  let
                      depth $ n-get blk |depth
                      tag $ if (= depth 1) :h1 $ if (= depth 2) :h2
                        if (= depth 3) :h3 :h4
                    render-inlines-in tag ({}) (l-get blk |children)
                (= t |paragraph)
                  render-inlines-in :p ({}) (l-get blk |children)
                (= t |blockquote)
                  blockquote ({})
                    render-blocks $ l-get blk |children
                (= t |list)
                  let
                      ordered? $ b-get blk |ordered
                      task-list? $ b-get blk |taskList
                      tag $ if ordered? :ol :ul
                      props $ if task-list?
                        {} $ :class-name |contains-task-list
                        {}
                    create-list-element tag props $ -> (l-get blk |items)
                      map-indexed $ fn (idx item)
                        let
                            has-chk? $ has-val? item |checked
                            checked? $ b-get item |checked
                          [] idx $ li ({})
                            if has-chk?
                              Some $ input $ {} (:type |checkbox) (:checked checked?) (:disabled true)
                              , None
                            render-blocks $ l-get item |children
                (= t |table)
                  div
                    {} (:class-name |tableScroll) (:tab-index 0)
                    table-el ({})
                      thead-el ({})
                        create-list-element :tr ({})
                          -> (l-list-get blk |header)
                            map-indexed $ fn (idx cell)
                              [] idx $ render-inlines-in :th ({}) cell
                      create-list-element :tbody ({})
                        -> (l-rows-get blk |rows)
                          map-indexed $ fn (r-idx row)
                            [] r-idx $ create-list-element :tr ({})
                              -> row $ map-indexed $ fn (c-idx cell)
                                [] c-idx $ render-inlines-in :td ({}) cell
                (= t |code)
                  pre ({})
                    code ({})
                      <> $ s-get blk |text
                (= t |lego)
                  comp-lego-card $ l-get blk |blocks
                (= t |lego-loading)
                  small-el ({})
                    <> $ s-get blk |text
                (= t |hr)
                  hr $ {}
                true $ div $ {}
          :schema $ quote $ Fn JsObject (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
        'render-blocks $ %{} 'CodeEntry
          :code $ quote $ defn render-blocks (blocks)
            create-list-element :div ({})
              -> blocks $ map-indexed $ fn (idx blk)
                [] idx $ render-block blk
          :schema $ quote $ Fn (List JsObject) (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
        'render-inline $ %{} 'CodeEntry
          :code $ quote $ defn render-inline (node)
            let
                t $ s-get node |type
              cond
                  = t |text
                  <> $ s-get node |text
                (= t |strong)
                  render-inlines-in :strong ({}) (l-get node |children)
                (= t |em)
                  render-inlines-in :em ({}) (l-get node |children)
                (= t |del)
                  render-inlines-in :del ({}) (l-get node |children)
                (= t |codespan)
                  code ({})
                    <> $ s-get node |text
                (= t |br) (br-el)
                (= t |link)
                  render-inlines-in :a
                    {}
                      :href $ s-get node |href
                      :target |_blank
                      :rel |noreferrer
                    l-get node |children
                true $ span $ {}
          :schema $ quote $ Fn JsObject (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
        'render-inlines-in $ %{} 'CodeEntry
          :code $ quote $ defn render-inlines-in (tag props nodes)
            create-list-element tag props $ -> nodes $ map-indexed
              fn (idx node)
                [] idx $ render-inline node
          :schema $ quote $ Fn Tag (Map Tag String) (List JsObject) (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
        'render-lego-block $ %{} 'CodeEntry
          :code $ quote $ defn render-lego-block (blk)
            let
                t $ s-get blk |type
                props $ o-get blk |props
              cond
                  = t |Statistic
                  comp-statistic (s-get props |title) (s-get props |value) (s-get props |suffix) (has-val? props |percent) (n-get props |percent)
                (= t |Progress)
                  comp-progress (n-get props |percent) true false
                (= t |MetricGrid)
                  comp-metric-grid $ l-get props |items
                (= t |Descriptions)
                  comp-descriptions (s-get props |title) (l-get props |items)
                (= t |Alert)
                  comp-alert (s-get props |type) (s-get props |title) (s-get props |description)
                (= t |Steps)
                  comp-steps (n-get props |current) (l-get props |items)
                true $ div $ {}
          :schema $ quote $ Fn JsObject (-> respo.schema/Element) (:features :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.answer $ :require
          respo.core :refer $ defcomp div span pre code blockquote li input hr <> create-list-element
          app.dom :refer $ table-el thead-el small-el br-el
          app.data :refer $ s-get n-get b-get has-val? o-get l-get l-list-get l-rows-get
          app.comp.ui :refer $ comp-card comp-statistic comp-progress comp-metric-grid comp-descriptions comp-alert comp-steps
    'app.comp.cache $ %{} 'FileEntry
      :defs $ {}
        'comp-cache-dialog $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-cache-dialog (snap)
            let
                t $ o-get snap |t
                docs $ l-get snap |cachedDocs
              div
                {}
                  :class-name $ if (b-get snap |cacheClosing) "|overlay closing" |overlay
                  :on-click $ event-fn (e d!)
                    when
                      same-target? $ raw-event e
                      (sidechat-controller) .close-cache!
                  :on-keydown $ fn (e d!)
                    when
                      = |Escape $ :key $ keyboard-info e
                      (sidechat-controller) .close-cache!
                form-el
                  {} (:class-name "|history cacheDialog") (:role |dialog)
                    :aria-label $ s-get t |cacheTitle
                    :on-submit $ event-fn (e d!)
                      prevent-def! $ raw-event e
                  header-el ({})
                    b-el ({})
                      <> $ s-get t |cacheTitle
                    button
                      {} (:type |button)
                        :title $ s-get t |cacheCloseTitle
                        :auto-focus true
                        :on-click $ fn (e d!)
                          (sidechat-controller) .close-cache!
                      icon-x
                  small-el ({})
                    <> $ s-get t |cacheNote
                  div
                    {} $ :class-name |chatList
                    if (empty? docs)
                      Some $ p ({})
                        <> $ s-get t |cacheEmpty
                      , None
                    create-list-element :div ({})
                      -> docs $ map $ fn (doc)
                        [] (s-get doc |id) (comp-cached-doc doc t)
                  button
                    {} (:type |button)
                      :disabled $ empty? docs
                      :on-click $ fn (e d!)
                        (sidechat-controller) .clear-documents!
                    <> $ s-get t |cacheClearBtn
          :schema $ quote $ Fn JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
        'comp-cached-doc $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-cached-doc (doc t)
            let
                doc-id $ s-get doc |id
                text-len $ count $ s-get doc |text
                p-size $ n-get doc |pageSize
              details-el ({})
                summary-el ({})
                  <> $ str (s-get doc |source) "| · " (s-get doc |lengthLabel) (s-get t |cacheCharsSuffix)
                pre ({})
                  <> $ s-get doc |slice
                if (> text-len p-size)
                  Some $ div
                    {} $ :class-name |row
                    button
                      {} (:type |button)
                        :disabled $ not $ b-get doc |hasPrev
                        :on-click $ fn (e d!)
                          (sidechat-controller) .page-cached-doc! doc-id -1
                      <> $ s-get t |cachePrevSlice
                    small-el ({})
                      <> $ s-get doc |rangeLabel
                    button
                      {} (:type |button)
                        :disabled $ not $ b-get doc |hasNext
                        :on-click $ fn (e d!)
                          (sidechat-controller) .page-cached-doc! doc-id 1
                      <> $ s-get t |cacheNextSlice
                  , None
          :schema $ quote $ Fn JsObject JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.cache $ :require
          respo.core :refer $ defcomp div p pre button <> keyboard-info create-list-element event-fn
          app.dom :refer $ form-el header-el b-el small-el details-el summary-el
          app.data :refer $ s-get n-get b-get o-get l-get same-target? prevent-def! raw-event sidechat-controller
          app.comp.icons :refer $ icon-x
    'app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (snap)
            let
                t $ o-get snap |t
                ready? $ b-get snap |ready
                storage-error $ s-get snap |storageError
                debug? $ b-get snap |debug
                busy? $ b-get snap |busy
                manual? $ b-get snap |manual
                connected? $ b-get snap |connected
                tools $ l-get snap |tools
                model-name $ s-get snap |modelName
                has-key? $ b-get snap |hasKey
                dest-changed? $ b-get snap |destinationChanged
                start $ n-get snap |start
                total $ n-get snap |total
                visible-count $ n-get snap |visibleCount
                page-size $ n-get snap |pageSize
                past? $ b-get snap |past
                away? $ b-get snap |away
                transcript $ l-get snap |transcript
                has-approval? $ has-val? snap |approval
                approval $ o-get snap |approval
                draft $ s-get snap |draft
                permission $ s-get snap |permission
                provider-label $ s-get snap |providerLabel
                has-stats? $ has-val? snap |stats
                stats $ o-get snap |stats
              if (not ready?)
                main-el ({})
                  <> $ if (= storage-error |) (s-get t |loadingSession) storage-error
                div
                  {} $ :class-name |app-shell
                  header-el
                    {} $ :class-name |toolbar
                    nav-el
                      {} $ :class-name |tabs
                      button
                        {} (:type |button)
                          :class-name $ if debug? | |active
                          :on-click $ fn (e d!)
                            (sidechat-controller) .set-debug! false
                        icon-messages
                        <> $ s-get t |tabChat
                      button
                        {} (:type |button)
                          :class-name $ if debug? |active |
                          :on-click $ fn (e d!)
                            (sidechat-controller) .set-debug! true
                        icon-blocks
                        <> $ s-get t |tabWebmcp
                        em-el ({})
                          <> $ str $ count tools
                    button
                      {} (:type |button) (:class-name |langToggle)
                        :title $ s-get t |langToggleTitle
                        :aria-label $ s-get t |langToggleTitle
                        :on-click $ fn (e d!)
                          (sidechat-controller) .toggle-locale!
                      <> $ s-get t |langToggleLabel
                    button
                      {} (:type |button)
                        :title $ s-get t |btnHistory
                        :on-click $ fn (e d!)
                          (sidechat-controller) .open-history!
                      icon-history
                    button
                      {} (:type |button)
                        :title $ s-get t |btnNewChat
                        :on-click $ fn (e d!)
                          (sidechat-controller) .new-chat!
                      icon-plus
                    button
                      {} (:type |button)
                        :title $ s-get t |btnSettings
                        :disabled busy?
                        :on-click $ fn (e d!)
                          (sidechat-controller) .open-settings!
                      icon-settings
                  if (not= storage-error |)
                    Some $ small-el
                      {} $ :role |alert
                      <> storage-error
                    , None
                  button
                    {} (:type |button) (:class-name |site)
                      :on-click $ fn (e d!)
                        (sidechat-controller) .set-debug! true
                    icon-globe
                    span
                      {} $ :class-name |site-host
                      <> $ s-get snap |pageHost
                    comp-tag (s-get snap |statusText) connected? true
                  if debug?
                    div
                      {} $ :style $ {} (:display :contents)
                      comp-debug-panel snap
                    div
                      {} $ :style $ {} (:display :flex) (:flex 1) (:flex-direction :column) (:min-height 0)
                      main-el
                        {} (:class-name |transcript)
                          :on-scroll $ event-fn (e d!)
                            (sidechat-controller) .on-transcript-scroll! $ raw-event e
                        div
                          {} $ :class-name |transcriptContent
                          if dest-changed?
                            Some $ comp-alert |warning (s-get t |destChangedTitle) (s-get t |destChangedDesc)
                            , None
                          if
                            = 0 $ n-get snap |linesCount
                            Some $ div
                              {} $ :class-name |welcome
                              img $ {} (:class-name |welcomeIcon) (:src |/icons/128.png) (:alt |)
                              h1 ({})
                                <> $ s-get t |welcomeTitle
                              p ({})
                                <> $ str (s-get t |welcomeLine1Prefix) model-name $ s-get t |welcomeLine1Suffix
                                br-el
                                <> $ s-get t |welcomeLine2
                              if (not has-key?)
                                Some $ button
                                  {} (:type |button) (:class-name |primary)
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .open-settings!
                                  icon-key-round
                                  <> $ s-get t |btnConfigureModel
                                , None
                              div
                                {} $ :class-name |suggestions
                                if
                                  > (count tools) 0
                                  Some $ button
                                    {} (:type |button)
                                      :on-click $ fn (e d!)
                                        (sidechat-controller) .send! $ s-get t |suggestPageToolsPrompt
                                    <> $ s-get t |suggestPageToolsLabel
                                    icon-arrow-up-right
                                  , None
                                button
                                  {} (:type |button)
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .send! $ s-get t |suggestExplainPrompt
                                  <> $ s-get t |suggestExplainLabel
                                  icon-arrow-up-right
                                button
                                  {} (:type |button)
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .set-debug! true
                                  icon-plug-zap
                                  <> $ s-get t |suggestInspectTools
                                  icon-arrow-up-right
                            , None
                          if (> start 0)
                            Some $ button
                              {} (:type |button) (:class-name |older)
                                :on-click $ fn (e d!)
                                  let
                                      prev-start $ if
                                        > (- start page-size) 0
                                        - start page-size
                                        , 0
                                    (sidechat-controller) .view-page! prev-start start
                              <> $ str (s-get t |olderPrefix) start $ s-get t |olderSuffix
                            , None
                          create-list-element :div ({})
                            -> transcript $ map $ fn (line)
                              let
                                  role $ s-get line |role
                                [] (s-get line |key)
                                  article-el
                                    {} $ :class-name role
                                    if (= role |assistant)
                                      div ({})
                                        b-el ({}) (icon-audio-lines) (<> model-name)
                                        comp-answer $ l-get line |blocks
                                      <> $ s-get line |content
                          if
                            and (not past?) busy? $ not has-approval?
                            Some $ small-el
                              {} $ :role |status
                              <> $ s-get snap |progressStatus
                            , None
                          if has-stats?
                            Some $ comp-stats stats (n-get snap |limit) t
                            , None
                        if (b-get snap |hasAnswer)
                          Some $ button
                            {} (:type |button) (:class-name |answerStart)
                              :title $ s-get t |btnAnswerStartTitle
                              :on-click $ fn (e d!)
                                (sidechat-controller) .jump-to-answer!
                            icon-arrow-up
                            <> $ s-get t |btnAnswerStart
                          , None
                      if (or away? past?)
                        Some $ div
                          {} $ :class-name |pageActions
                          if past?
                            Some $ small-el ({})
                              <> $ str (+ start 1) "|–" (+ start visible-count) "| / " total
                            , None
                          if past?
                            Some $ button
                              {} (:type |button)
                                :on-click $ fn (e d!)
                                  let
                                      next-start $ + start visible-count
                                      next-end $ if
                                        < (+ next-start page-size) total
                                        + next-start page-size
                                        , total
                                    (sidechat-controller) .view-page! next-start next-end
                              <> $ s-get t |btnNextPage
                            , None
                          button
                            {} (:type |button)
                              :on-click $ fn (e d!)
                                (sidechat-controller) .latest!
                            icon-chevron-down |
                            <> $ s-get t |btnLatest
                        , None
                      if has-approval?
                        Some $ section-el
                          {} $ :class-name |confirm
                          b-el ({})
                            <> $ str (s-get t |approvalPrefix) (s-get approval |toolName) (s-get t |approvalSuffix)
                          pre ({})
                            <> $ s-get approval |argsPretty
                          small-el ({})
                            <> $ str (s-get t |approvalHintPrefix) (s-get snap |pageHost) (s-get t |approvalHintMid) provider-label $ s-get t |approvalHintSuffix
                          div
                            {} $ :class-name |row
                            button
                              {} (:type |button)
                                :on-click $ fn (e d!)
                                  (sidechat-controller) .resolve-approval! false
                              <> $ s-get t |btnReject
                            button
                              {} (:type |button) (:class-name |primary)
                                :on-click $ fn (e d!)
                                  (sidechat-controller) .resolve-approval! true
                              <> $ s-get t |btnAllowOnce
                        , None
                      footer-el ({})
                        textarea $ {} (:rows 2)
                          :placeholder $ s-get t |composerPlaceholder
                          :value draft
                          :title $ s-get t |composerTitle
                          :on-click $ fn (e d!)
                            (sidechat-controller) .reset-recall!
                          :on-input $ event-fn (e d!)
                            (sidechat-controller) .set-draft! $ event-value e
                          :on-keydown $ event-fn (e d!)
                            (sidechat-controller) .handle-composer-key-down! $ raw-event e
                        if (b-get snap |showHint)
                          Some $ small-el
                            {} (:role |status) (:class-name |autoHint)
                            <> $ str (s-get t |autoHintPrefix) provider-label $ s-get t |autoHintSuffix
                          , None
                        div
                          {} $ :class-name "|row controls"
                          button
                            {} (:type |button) (:class-name |provider)
                              :title $ str model-name "| · " provider-label
                              :disabled busy?
                              :on-click $ fn (e d!)
                                (sidechat-controller) .open-settings!
                            i-el $ {} $ :class-name (if has-key? |on |)
                            span ({})
                              <> $ s-get snap |providerShortLabel
                            icon-chevron-down |
                          button
                            {} (:type |button) (:class-name |cacheButton)
                              :aria-label $ s-get t |btnCache
                              :title $ s-get t |btnCache
                              :on-click $ fn (e d!)
                                (sidechat-controller) .open-cache!
                            icon-database
                          select
                            {}
                              :aria-label $ s-get t |permAriaLabel
                              :data-mode permission
                              :title $ if (= permission |auto)
                                str (s-get t |autoHintPrefix) provider-label
                                s-get t |permTitleDefault
                              :value permission
                              :on-change $ fn (e d!)
                                (sidechat-controller) .change-permission! $ event-value e
                            option
                              {} $ :value |ask
                              <> $ s-get t |permAsk
                            option
                              {} $ :value |auto
                              <> $ s-get t |permAuto
                            option
                              {} $ :value |off
                              <> $ s-get t |permOff
                          if busy?
                            button
                              {} (:type |button)
                                :title $ s-get t |stop
                                :class-name |primary
                                :on-click $ fn (e d!)
                                  (sidechat-controller) .abort-task!
                              icon-square
                            button
                              {} (:type |button)
                                :title $ s-get t |send
                                :class-name |primary
                                :disabled $ or
                                  = (s-trim draft) |
                                  , manual? dest-changed?
                                :on-click $ fn (e d!)
                                  (sidechat-controller) .send! draft
                              icon-arrow-up
                  if (b-get snap |cacheOpen)
                    Some $ comp-cache-dialog snap
                    , None
                  if (b-get snap |historyOpen)
                    Some $ comp-history-dialog snap
                    , None
                  if (b-get snap |settingsOpen)
                    Some $ comp-settings-dialog snap
                    , None
          :schema $ quote $ Fn JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo.core :refer $ defcomp div span p h1 img pre button textarea select option <> event-value create-list-element event-fn
          app.dom :refer $ header-el footer-el main-el nav-el article-el section-el small-el b-el em-el i-el br-el
          app.data :refer $ s-get n-get b-get has-val? o-get l-get s-trim raw-event sidechat-controller
          app.comp.icons :refer $ icon-messages icon-blocks icon-history icon-plus icon-settings icon-globe icon-key-round icon-arrow-up-right icon-plug-zap icon-audio-lines icon-arrow-up icon-chevron-down icon-database icon-square
          app.comp.ui :refer $ comp-tag comp-alert
          app.comp.answer :refer $ comp-answer
          app.comp.stats :refer $ comp-stats
          app.comp.debug :refer $ comp-debug-panel
          app.comp.settings :refer $ comp-settings-dialog
          app.comp.history :refer $ comp-history-dialog
          app.comp.cache :refer $ comp-cache-dialog
    'app.comp.debug $ %{} 'FileEntry
      :defs $ {}
        'comp-debug-panel $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-debug-panel (snap)
            let
                t $ o-get snap |t
                tools $ l-get snap |tools
                logs $ l-str-get snap |logs
                connected? $ b-get snap |connected
                page-error $ s-get snap |pageError
                disabled? $ or (b-get snap |busy) (b-get snap |manual)
              main-el
                {} $ :class-name |debug
                comp-card true $ div ({})
                  div
                    {} $ :class-name |row
                    b-el ({})
                      <> $ s-get t |debugPageTools
                    button
                      {} (:type |button)
                        :title $ s-get t |debugRefreshTitle
                        :on-click $ fn (e d!)
                          (sidechat-controller) .refresh!
                      icon-refresh
                  small-el ({})
                    <> $ str (s-get snap |pageApi) "| · " (s-get snap |stamp) (s-get t |debugAutoDetectSuffix)
                  if (not= page-error |)
                    Some $ comp-alert |info page-error |
                    , None
                  if
                    and connected? $ empty? tools
                    Some $ p ({})
                      <> $ s-get t |debugNoTools
                    , None
                  if
                    not $ empty? tools
                    Some $ p ({})
                      <> $ s-get t |debugManualWarn
                    , None
                create-list-element :div ({})
                  -> tools $ map $ fn (tool)
                    [] (s-get tool |key) (comp-debug-tool tool disabled? t)
                div
                  {} $ :class-name |row
                  b-el ({})
                    <> $ str (s-get t |debugLogsPrefix) (count logs)
                  button
                    {} (:type |button)
                      :on-click $ fn (e d!)
                        (sidechat-controller) .clear-logs!
                    <> $ s-get t |clear
                if (empty? logs)
                  small-el ({})
                    <> $ s-get t |debugNoLogs
                  create-list-element :div ({})
                    -> logs $ map-indexed $ fn (idx entry)
                      [] idx $ pre ({}) (<> entry)
          :schema $ quote $ Fn JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
        'comp-debug-tool $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-debug-tool (tool disabled? t)
            let
                t-key $ s-get tool |key
                waiting? $ b-get tool |waiting
                output $ s-get tool |output
              details-el ({})
                summary-el ({}) (icon-blocks)
                  <> $ s-get tool |name
                  icon-chevron-down |icon-end
                p ({})
                  <> $ s-get tool |description
                details-el ({})
                  summary-el ({})
                    <> $ s-get t |debugViewSchema
                    icon-chevron-down |icon-end
                  pre ({})
                    <> $ s-get tool |schemaPretty
                label-el ({})
                  <> $ s-get t |debugArgsJson
                  textarea $ {} (:rows 5) (:spell-check false)
                    :value $ s-get tool |input
                    :on-input $ fn (e d!)
                      (sidechat-controller) .set-tool-input! t-key $ event-value e
                button
                  {} (:type |button) (:class-name |primary)
                    :disabled $ or disabled? waiting?
                    :on-click $ fn (e d!)
                      (sidechat-controller) .run-debug-tool! t-key
                  icon-play
                  <> $ if waiting? (s-get t |debugRunning) (s-get t |debugRunInPage)
                if (not= output |)
                  Some $ pre ({}) (<> output)
                  , None
          :schema $ quote $ Fn JsObject Bool JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.debug $ :require
          respo.core :refer $ defcomp div p pre button textarea <> event-value create-list-element
          app.dom :refer $ main-el b-el small-el details-el summary-el label-el
          app.data :refer $ s-get b-get o-get l-get l-str-get sidechat-controller
          app.comp.icons :refer $ icon-refresh icon-blocks icon-chevron-down icon-play
          app.comp.ui :refer $ comp-card comp-alert
    'app.comp.history $ %{} 'FileEntry
      :defs $ {} $ 'comp-history-dialog
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-history-dialog (snap)
            let
                t $ o-get snap |t
                rows $ l-get snap |historyRows
                query $ s-get snap |historyQuery
                editing-id $ s-get snap |historyEditingId
                edit-draft $ s-get snap |historyEditDraft
                deleting-id $ s-get snap |historyDeletingId
                total-matches $ n-get snap |historyTotalMatches
                shown-count $ n-get snap |historyCount
              div
                {}
                  :class-name $ if (b-get snap |historyClosing) "|overlay closing" |overlay
                  :on-click $ event-fn (e d!)
                    when
                      same-target? $ raw-event e
                      (sidechat-controller) .close-history!
                  :on-keydown $ fn (e d!)
                    when
                      = |Escape $ :key $ keyboard-info e
                      (sidechat-controller) .close-history!
                form-el
                  {} (:class-name |history) (:role |dialog)
                    :aria-label $ s-get t |historyTitle
                    :on-submit $ event-fn (e d!)
                      prevent-def! $ raw-event e
                      (sidechat-controller) .submit-rename-history!
                  header-el ({})
                    b-el ({})
                      <> $ s-get t |historyTitle
                    button
                      {} (:type |button)
                        :on-click $ fn (e d!)
                          (sidechat-controller) .new-chat!
                      icon-plus
                      <> $ s-get t |btnNewChat
                    button
                      {} (:type |button)
                        :title $ s-get t |close
                        :on-click $ fn (e d!)
                          (sidechat-controller) .close-history!
                      icon-x
                  input $ {} (:auto-focus true)
                    :placeholder $ s-get t |historySearchPlaceholder
                    :value query
                    :on-input $ fn (e d!)
                      (sidechat-controller) .set-history-query! $ event-value e
                  if (b-get snap |historyFailed)
                    Some $ small-el
                      {} $ :role |alert
                      <> $ s-get t |historyError
                    , None
                  div
                    {} $ :class-name |chatList
                    if (empty? rows)
                      Some $ p ({})
                        <> $ if (= query |) (s-get t |historyEmpty) (s-get t |historyNoMatch)
                      , None
                    create-list-element :div ({})
                      -> rows $ map $ fn (c)
                        let
                            cid $ s-get c |id
                            ctitle $ s-get c |title
                            active? $ b-get c |active
                          [] cid $ div
                            {} (:class-name |chatRow)
                              :aria-current $ if active? |true |false
                            cond
                                = editing-id cid
                                div
                                  {} (:class-name |chatRow)
                                    :style $ {} (:flex 1) (:padding 0)
                                  input $ {}
                                    :aria-label $ s-get t |historyTitleAria
                                    :auto-focus true
                                    :max-length 80
                                    :value edit-draft
                                    :on-input $ fn (e d!)
                                      (sidechat-controller) .set-history-edit-draft! $ event-value e
                                  button
                                    {} (:type |submit)
                                      :title $ s-get t |historySaveTitle
                                      :disabled $ = (s-trim edit-draft) |
                                    icon-check
                                  button
                                    {} (:type |button)
                                      :title $ s-get t |cancel
                                      :on-click $ fn (e d!)
                                        (sidechat-controller) .cancel-rename-history!
                                    icon-x
                              (= deleting-id cid)
                                div
                                  {} (:class-name |chatRow)
                                    :style $ {} (:flex 1) (:padding 0)
                                  span ({})
                                    <> $ str (s-get t |historyDeletePrefix) (s-slice ctitle 0 12) (s-get t |historyDeleteSuffix)
                                  button
                                    {} (:type |button) (:class-name |danger)
                                      :on-click $ fn (e d!)
                                        (sidechat-controller) .confirm-delete-history! cid
                                    <> $ s-get t |historyConfirmDelete
                                  button
                                    {} (:type |button)
                                      :on-click $ fn (e d!)
                                        (sidechat-controller) .cancel-delete-history!
                                    <> $ s-get t |cancel
                              true $ div
                                {} (:class-name |chatRow)
                                  :style $ {} (:flex 1) (:padding 0)
                                button
                                  {} (:type |button) (:class-name |chatLink)
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .choose-chat! cid
                                  span ({}) (<> ctitle)
                                  small-el ({})
                                    <> $ str (s-get c |providerLabel) "| · " (s-get c |updatedLabel)
                                      if active? (s-get t |historyCurrentSuffix) |
                                button
                                  {} (:type |button)
                                    :title $ s-get t |historyRename
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .start-rename-history! cid ctitle
                                  icon-pencil
                                button
                                  {} (:type |button)
                                    :title $ s-get t |historyDelete
                                    :on-click $ fn (e d!)
                                      (sidechat-controller) .start-delete-history! cid
                                  icon-trash
                    if (> total-matches shown-count)
                      Some $ button
                        {} (:type |button) (:class-name |older)
                          :on-click $ fn (e d!)
                            (sidechat-controller) .show-more-history!
                        <> $ str (s-get t |historyMorePrefix) (- total-matches shown-count) (s-get t |historyMoreSuffix)
                      , None
                  small-el ({})
                    <> $ s-get t |historyNote
          :schema $ quote $ Fn JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.history $ :require
          respo.core :refer $ defcomp div span p button input <> event-value keyboard-info create-list-element event-fn
          app.dom :refer $ form-el header-el b-el small-el
          app.data :refer $ s-get n-get b-get o-get l-get s-trim s-slice same-target? prevent-def! raw-event sidechat-controller
          app.comp.icons :refer $ icon-plus icon-x icon-check icon-pencil icon-trash
    'app.comp.icons $ %{} 'FileEntry
      :defs $ {}
        'icon-arrow-up $ %{} 'CodeEntry
          :code $ quote $ defn icon-arrow-up () (icon-svg "|<path d=\"m5 12 7-7 7 7\"/><path d=\"M12 19V5\"/>" |)
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-arrow-up-right $ %{} 'CodeEntry
          :code $ quote $ defn icon-arrow-up-right () (icon-svg "|<path d=\"M7 7h10v10\"/><path d=\"M7 17 17 7\"/>" |icon-end)
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-audio-lines $ %{} 'CodeEntry
          :code $ quote $ defn icon-audio-lines ()
            icon-svg "|<path d=\"M2 10v3\"/><path d=\"M6 6v11\"/><path d=\"M10 3v18\"/><path d=\"M14 8v7\"/><path d=\"M18 5v13\"/><path d=\"M22 10v3\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-blocks $ %{} 'CodeEntry
          :code $ quote $ defn icon-blocks ()
            icon-svg "|<rect width=\"7\" height=\"7\" x=\"14\" y=\"3\" rx=\"1\"/><path d=\"M10 21V8a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-5a1 1 0 0 0-1-1H3\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-check $ %{} 'CodeEntry
          :code $ quote $ defn icon-check () (icon-svg "|<path d=\"M20 6 9 17l-5-5\"/>" |)
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-chevron-down $ %{} 'CodeEntry
          :code $ quote $ defn icon-chevron-down (extra-cls) (icon-svg "|<path d=\"m6 9 6 6 6-6\"/>" extra-cls)
          :schema $ quote $ Fn String (-> respo.schema/Element)
        'icon-database $ %{} 'CodeEntry
          :code $ quote $ defn icon-database ()
            icon-svg "|<ellipse cx=\"12\" cy=\"5\" rx=\"9\" ry=\"3\"/><path d=\"M3 5V19A9 3 0 0 0 21 19V5\"/><path d=\"M3 12A9 3 0 0 0 21 12\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-globe $ %{} 'CodeEntry
          :code $ quote $ defn icon-globe ()
            icon-svg "|<circle cx=\"12\" cy=\"12\" r=\"10\"/><path d=\"M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20\"/><path d=\"M2 12h20\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-history $ %{} 'CodeEntry
          :code $ quote $ defn icon-history ()
            icon-svg "|<path d=\"M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8\"/><path d=\"M3 3v5h5\"/><path d=\"M12 7v5l4 2\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-key-round $ %{} 'CodeEntry
          :code $ quote $ defn icon-key-round ()
            icon-svg "|<path d=\"M2.586 17.414A2 2 0 0 0 2 18.828V21a1 1 0 0 0 1 1h3a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h1a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h.172a2 2 0 0 0 1.414-.586l.814-.814a6.5 6.5 0 1 0-4-4z\"/><circle cx=\"16.5\" cy=\"7.5\" r=\".5\" fill=\"currentColor\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-messages $ %{} 'CodeEntry
          :code $ quote $ defn icon-messages ()
            icon-svg "|<path d=\"M14 9a2 2 0 0 1-2 2H6l-4 4V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z\"/><path d=\"M18 9h2a2 2 0 0 1 2 2v11l-4-4h-6a2 2 0 0 1-2-2v-1\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-pencil $ %{} 'CodeEntry
          :code $ quote $ defn icon-pencil ()
            icon-svg "|<path d=\"M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-play $ %{} 'CodeEntry
          :code $ quote $ defn icon-play () (icon-svg "|<polygon points=\"6 3 20 12 6 21 6 3\"/>" |)
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-plug-zap $ %{} 'CodeEntry
          :code $ quote $ defn icon-plug-zap ()
            icon-svg "|<path d=\"M6.3 20.3a2.4 2.4 0 0 0 3.4 0L12 18l-6-6-2.3 2.3a2.4 2.4 0 0 0 0 3.4Z\"/><path d=\"m2 22 3-3\"/><path d=\"M7.5 13.5 10 11\"/><path d=\"M10.5 16.5 13 14\"/><path d=\"m18 3-4 4h6l-4 4\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-plus $ %{} 'CodeEntry
          :code $ quote $ defn icon-plus () (icon-svg "|<path d=\"M5 12h14\"/><path d=\"M12 5v14\"/>" |)
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-refresh $ %{} 'CodeEntry
          :code $ quote $ defn icon-refresh ()
            icon-svg "|<path d=\"M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8\"/><path d=\"M21 3v5h-5\"/><path d=\"M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16\"/><path d=\"M8 16H3v5\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-settings $ %{} 'CodeEntry
          :code $ quote $ defn icon-settings ()
            icon-svg "|<path d=\"M20 7h-9\"/><path d=\"M14 17H5\"/><circle cx=\"17\" cy=\"17\" r=\"3\"/><circle cx=\"7\" cy=\"7\" r=\"3\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-square $ %{} 'CodeEntry
          :code $ quote $ defn icon-square ()
            icon-svg "|<rect width=\"16\" height=\"16\" x=\"4\" y=\"4\" rx=\"2\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-svg $ %{} 'CodeEntry
          :code $ quote $ defn icon-svg (body extra-cls)
            let
                cls $ if (= extra-cls |) |icon-wrap $ str "|icon-wrap " extra-cls
              span $ {} (:class-name cls)
                :innerHTML $ str "|<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"17\" height=\"17\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" body |</svg>
          :schema $ quote $ Fn String String (-> respo.schema/Element)
        'icon-trash $ %{} 'CodeEntry
          :code $ quote $ defn icon-trash ()
            icon-svg "|<path d=\"M3 6h18\"/><path d=\"M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6\"/><path d=\"M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2\"/>" |
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-x $ %{} 'CodeEntry
          :code $ quote $ defn icon-x () (icon-svg "|<path d=\"M18 6 6 18\"/><path d=\"m6 6 12 12\"/>" |)
          :schema $ quote $ Fn (-> respo.schema/Element)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.icons $ :require
          respo.core :refer $ span
    'app.comp.settings $ %{} 'FileEntry
      :defs $ {} $ 'comp-settings-dialog
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-settings-dialog (snap)
            let
                t $ o-get snap |t
                p-id $ s-get snap |settingsProvider
                err $ s-get snap |settingsError
                locale-pref $ s-get snap |localePref
              div
                {}
                  :class-name $ if (b-get snap |settingsClosing) "|overlay closing" |overlay
                  :on-click $ event-fn (e d!)
                    when
                      same-target? $ raw-event e
                      (sidechat-controller) .close-settings!
                  :on-keydown $ fn (e d!)
                    when
                      = |Escape $ :key $ keyboard-info e
                      (sidechat-controller) .close-settings!
                form-el
                  {} $ :on-submit $ event-fn (e d!)
                    prevent-def! $ raw-event e
                    (sidechat-controller) .save-settings!
                  header-el ({})
                    b-el ({})
                      <> $ s-get t |settingsTitle
                    button
                      {} (:type |button)
                        :title $ s-get t |close
                        :on-click $ fn (e d!)
                          (sidechat-controller) .close-settings!
                      icon-x
                  div
                    {} $ :class-name |tabs
                    button
                      {} (:type |button)
                        :class-name $ if (= p-id |official) |active |
                        :on-click $ fn (e d!)
                          (sidechat-controller) .set-settings-provider! |official
                      <> $ s-get t |providerOfficial
                    button
                      {} (:type |button)
                        :class-name $ if (= p-id |custom) |active |
                        :on-click $ fn (e d!)
                          (sidechat-controller) .set-settings-provider! |custom
                      <> $ s-get t |providerCustom
                  if (= p-id |official)
                    Some $ div ({})
                      p ({})
                        comp-tag (s-get t |tagRecommended) true false
                        <> $ s-get t |officialDirectDesc
                      p ({})
                        <> $ str (s-get snap |settingsBuiltInName) "| · " $ s-get snap |settingsBuiltInId
                      code ({})
                        <> $ s-get snap |settingsBuiltInEndpoint
                    , None
                  if (= p-id |custom)
                    Some $ div ({})
                      p ({})
                        <> $ s-get t |customApiDesc
                      label-el ({})
                        <> $ s-get t |labelBaseUrl
                        input $ {}
                          :value $ s-get snap |settingsBaseUrl
                          :placeholder |https://api.example.com/v1
                          :on-input $ fn (e d!)
                            (sidechat-controller) .set-settings-base-url! $ event-value e
                      label-el ({})
                        <> $ s-get t |labelModelId
                        input $ {}
                          :value $ s-get snap |settingsModel
                          :placeholder $ s-get t |placeholderModelId
                          :on-input $ fn (e d!)
                            (sidechat-controller) .set-settings-model! $ event-value e
                    , None
                  label-el ({})
                    <> $ if (= p-id |custom) (s-get t |labelApiKey) (s-get t |labelAccessToken)
                    input $ {} (:type |password) (:auto-complete |off)
                      :placeholder $ if (= p-id |official) (s-get t |placeholderDeepSeekKey) (s-get t |placeholderCustomKey)
                      :value $ s-get snap |settingsToken
                      :on-input $ fn (e d!)
                        (sidechat-controller) .set-settings-token! $ event-value e
                  label-el ({})
                    <> $ s-get t |langLabel
                    select
                      {} (:class-name |langSelect)
                        :aria-label $ s-get t |langLabel
                        :value locale-pref
                        :on-change $ fn (e d!)
                          (sidechat-controller) .set-locale-pref! $ event-value e
                      option
                        {} $ :value |auto
                        <> $ s-get t |langAuto
                      option
                        {} $ :value |zh
                        <> $ s-get t |langZh
                      option
                        {} $ :value |en
                        <> $ s-get t |langEn
                  small-el ({})
                    <> $ s-get t |settingsKeyNote
                  p ({})
                    <> $ s-get t |settingsToolNote
                  if (not= err |)
                    Some $ p
                      {} $ :role |alert
                      <> err
                    , None
                  button
                    {} (:type |submit) (:class-name "|primary block")
                    icon-check
                    <> $ s-get t |save
          :schema $ quote $ Fn JsObject (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.settings $ :require
          respo.core :refer $ defcomp div p code button input select option <> event-value keyboard-info event-fn
          app.dom :refer $ form-el header-el b-el label-el small-el
          app.data :refer $ s-get b-get o-get same-target? prevent-def! raw-event sidechat-controller
          app.comp.icons :refer $ icon-x icon-check
          app.comp.ui :refer $ comp-tag
    'app.comp.stats $ %{} 'FileEntry
      :defs $ {} $ 'comp-stats
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-stats (m limit t)
            let
                hit $ n-get m |hit
                miss $ n-get m |miss
                total-cache $ + hit miss
                pct $ if (> total-cache 0)
                  str
                    n-fixed
                      * 100 $ / hit total-cache
                      , 1
                    , |%
                  s-get t |notProvided
                secs $ n-fixed
                  / (n-get m |ms) 1000
                  , 1
                reported $ n-get m |reported
                requests $ n-get m |requests
                cache-reports $ n-get m |cacheReports
                estimate $ n-get m |estimate
                tools $ n-get m |tools
                first-ms $ n-get m |first
                bar-pct $ clamp-pct $ n-round
                  * 100 $ / estimate limit
              details-el
                {} $ :class-name |stats
                summary-el ({})
                  <> $ str (s-get t |statsTaskPrefix) requests (s-get t |statsReqUnit) secs $ s-get t |statsSecUnit
                  icon-chevron-down |icon-end
                div ({})
                  <> $ str (s-get t |statsToolsPrefix) tools (s-get t |statsToolsMid) (n-get m |retries) (s-get t |statsRetrySuffix)
                    if (> first-ms 0)
                      str (s-get t |statsFirstTokenPrefix) first-ms "| ms"
                      , |
                if (> reported 0)
                  Some $ comp-metric-pair (s-get t |statsInputTokens)
                    str $ n-get m |input
                    s-get t |statsOutputTokens
                    str $ n-get m |output
                  , None
                div ({})
                  <> $ str (s-get t |statsUsagePrefix) reported |/ requests $ s-get t |statsUsageSuffix
                div ({})
                  <> $ str (s-get t |statsCacheHitPrefix) pct (s-get t |statsCacheReportsOpen) cache-reports |/ requests $ s-get t |statsCacheReportsClose
                if (> cache-reports 0)
                  Some $ div ({})
                    <> $ str (s-get t |statsHitPrefix) hit (s-get t |statsMissMid) miss $ s-get t |statsTokenSuffix
                  , None
                div ({})
                  <> $ str (s-get t |statsEstimatePrefix) estimate "| / " limit $ s-get t |statsTokenSuffix
                div ({}) (comp-progress bar-pct false true)
                  <> $ str (s-get t |statsCompactPrefix) (n-get m |compacted) (s-get t |statsCompactMid) (n-get m |trimmed) (s-get t |statsTrimSuffix)
                  if (> tools 0)
                    Some $ div ({})
                      <> $ str (s-get t |statsToolEstPrefix) (n-get m |rawToolTokens) "| → " (n-get m |sentToolTokens) (s-get t |statsTokenSuffix)
                    , None
          :schema $ quote $ Fn JsObject Number JsObject (-> respo.schema/Component) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.stats $ :require
          respo.core :refer $ defcomp div <>
          app.dom :refer $ details-el summary-el
          app.data :refer $ s-get n-get n-fixed n-round clamp-pct
          app.comp.icons :refer $ icon-chevron-down
          app.comp.ui :refer $ comp-metric-pair comp-progress
    'app.comp.ui $ %{} 'FileEntry
      :defs $ {}
        'comp-alert $ %{} 'CodeEntry
          :code $ quote $ defn comp-alert (kind title description)
            let
                k $ if (= kind |) |info kind
                cls $ str "|ui-alert " k
              div
                {} $ :class-name cls
                div
                  {} $ :class-name |ui-alert-title
                  <> title
                if (not= description |)
                  Some $ div
                    {} $ :class-name |ui-alert-desc
                    <> description
                  , None
          :schema $ quote $ Fn String String String (-> respo.schema/Element)
        'comp-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-card (pad-14? child)
            div
              {} $ :class-name $ if pad-14? "|ui-card pad-14" |ui-card
              , child
          :schema $ quote $ Fn Bool respo.schema/Element (-> respo.schema/Element)
        'comp-descriptions $ %{} 'CodeEntry
          :code $ quote $ defn comp-descriptions (title items)
            div
              {} $ :class-name |ui-descriptions
              if (not= title |)
                Some $ div
                  {} $ :class-name |ui-descriptions-title
                  <> title
                , None
              create-list-element :div
                {} $ :class-name |ui-descriptions-list
                -> items $ map-indexed $ fn (idx item)
                  [] idx $ div
                    {} $ :class-name |ui-descriptions-row
                    span
                      {} $ :class-name |ui-descriptions-label
                      <> $ s-get item |label
                    span
                      {} $ :class-name |ui-descriptions-value
                      <> $ s-get item |value
          :schema $ quote $ Fn String (List JsObject) (-> respo.schema/Element) (:features :js-ffi)
        'comp-metric-grid $ %{} 'CodeEntry
          :code $ quote $ defn comp-metric-grid (items)
            div
              {} $ :class-name |legoMetricGrid
              create-list-element :div
                {} $ :class-name |ui-metric-grid
                -> items $ map-indexed $ fn (idx item)
                  let
                      desc $ s-get item |description
                    [] idx $ div
                      {} $ :class-name |ui-metric-item
                      span
                        {} $ :class-name |ui-metric-label
                        <> $ s-get item |label
                      span
                        {} $ :class-name |ui-metric-value
                        <> $ s-get item |value
                      if (not= desc |)
                        Some $ span
                          {} $ :class-name |ui-metric-desc
                          <> desc
                        , None
          :schema $ quote $ Fn (List JsObject) (-> respo.schema/Element) (:features :js-ffi)
        'comp-metric-pair $ %{} 'CodeEntry
          :code $ quote $ defn comp-metric-pair (l1 v1 l2 v2)
            div
              {} $ :class-name |legoMetricGrid
              div
                {} $ :class-name |ui-metric-grid
                div
                  {} $ :class-name |ui-metric-item
                  span
                    {} $ :class-name |ui-metric-label
                    <> l1
                  span
                    {} $ :class-name |ui-metric-value
                    <> v1
                div
                  {} $ :class-name |ui-metric-item
                  span
                    {} $ :class-name |ui-metric-label
                    <> l2
                  span
                    {} $ :class-name |ui-metric-value
                    <> v2
          :schema $ quote $ Fn String String String String (-> respo.schema/Element)
        'comp-progress $ %{} 'CodeEntry
          :code $ quote $ defn comp-progress (percent show-text? thin?)
            let
                clamped $ clamp-pct percent
                cls $ if thin? "|ui-progress thin" |ui-progress
              div
                {} $ :class-name cls
                div
                  {} $ :class-name |ui-progress-track
                  div $ {} (:class-name |ui-progress-bar)
                    :style $ {} $ :width (str clamped |%)
                if show-text?
                  Some $ span
                    {} $ :class-name |ui-progress-text
                    <> $ str clamped |%
                  , None
          :schema $ quote $ Fn Number Bool Bool (-> respo.schema/Element) (:features :js-ffi)
        'comp-statistic $ %{} 'CodeEntry
          :code $ quote $ defn comp-statistic (title value suffix has-pct? percent)
            div
              {} $ :class-name |ui-statistic
              div
                {} $ :class-name |ui-statistic-title
                <> title
              div
                {} $ :class-name |ui-statistic-value
                span ({}) (<> value)
                if (not= suffix |)
                  Some $ span
                    {} $ :class-name |ui-statistic-suffix
                    <> suffix
                  , None
              if has-pct?
                Some $ comp-progress percent true false
                , None
          :schema $ quote $ Fn String String String Bool Number (-> respo.schema/Element) (:features :js-ffi)
        'comp-steps $ %{} 'CodeEntry
          :code $ quote $ defn comp-steps (current items)
            create-list-element :div
              {} $ :class-name |ui-steps
              -> items $ map-indexed $ fn (idx item)
                let
                    cls $ cond
                        < idx current
                        , "|ui-step done"
                      (= idx current) "|ui-step current"
                      true |ui-step
                    desc $ s-get item |description
                  [] idx $ div
                    {} $ :class-name cls
                    span
                      {} $ :class-name |ui-step-dot
                      <> $ str $ + idx 1
                    div
                      {} $ :class-name |ui-step-body
                      div
                        {} $ :class-name |ui-step-title
                        <> $ s-get item |title
                      if (not= desc |)
                        Some $ div
                          {} $ :class-name |ui-step-desc
                          <> desc
                        , None
          :schema $ quote $ Fn Number (List JsObject) (-> respo.schema/Element) (:features :js-ffi)
        'comp-tag $ %{} 'CodeEntry
          :code $ quote $ defn comp-tag (label success? status-dot?)
            let
                cls $ if success? "|ui-tag success" |ui-tag
              span
                {} $ :class-name cls
                if status-dot?
                  Some $ span $ {} (:class-name |ui-tag-dot)
                  , None
                <> label
          :schema $ quote $ Fn String Bool Bool (-> respo.schema/Element)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.ui $ :require
          respo.core :refer $ div span <> create-element create-list-element
          app.data :refer $ s-get clamp-pct
    'app.data $ %{} 'FileEntry
      :defs $ {}
        'SidechatController $ %{} 'CodeEntry
          :code $ quote $ deftrait SidechatController
            .toggle-locale! $ Fn T (-> Unit) (:generics T)
            .set-locale-pref! $ Fn T String (-> Unit) (:generics T)
            .subscribe! $ Fn T
              Fn JsObject (-> Unit) (:features :io :state)
              -> Unit
              :generics T
            .clear-documents! $ Fn T (-> Unit) (:generics T)
            .refresh! $ Fn T (-> Unit) (:generics T)
            .set-tool-input! $ Fn T String String (-> Unit) (:generics T)
            .run-debug-tool! $ Fn T String (-> Unit) (:generics T)
            .clear-logs! $ Fn T (-> Unit) (:generics T)
            .set-debug! $ Fn T Bool (-> Unit) (:generics T)
            .set-draft! $ Fn T String (-> Unit) (:generics T)
            .reset-recall! $ Fn T (-> Unit) (:generics T)
            .handle-composer-key-down! $ Fn T respo.dom/DomEvent (-> Unit) (:generics T)
            .change-permission! $ Fn T String (-> Unit) (:generics T)
            .resolve-approval! $ Fn T Bool (-> Unit) (:generics T)
            .abort-task! $ Fn T (-> Unit) (:generics T)
            .send! $ Fn T String (-> Unit) (:generics T)
            .latest! $ Fn T (-> Unit) (:generics T)
            .view-page! $ Fn T Number Number (-> Unit) (:generics T)
            .on-transcript-scroll! $ Fn T respo.dom/DomEvent (-> Unit) (:generics T)
            .jump-to-answer! $ Fn T (-> Unit) (:generics T)
            .open-settings! $ Fn T (-> Unit) (:generics T)
            .close-settings! $ Fn T (-> Unit) (:generics T)
            .set-settings-provider! $ Fn T String (-> Unit) (:generics T)
            .set-settings-base-url! $ Fn T String (-> Unit) (:generics T)
            .set-settings-model! $ Fn T String (-> Unit) (:generics T)
            .set-settings-token! $ Fn T String (-> Unit) (:generics T)
            .save-settings! $ Fn T (-> Unit) (:generics T)
            .open-history! $ Fn T (-> Unit) (:generics T)
            .close-history! $ Fn T (-> Unit) (:generics T)
            .set-history-query! $ Fn T String (-> Unit) (:generics T)
            .show-more-history! $ Fn T (-> Unit) (:generics T)
            .start-rename-history! $ Fn T String String (-> Unit) (:generics T)
            .set-history-edit-draft! $ Fn T String (-> Unit) (:generics T)
            .cancel-rename-history! $ Fn T (-> Unit) (:generics T)
            .submit-rename-history! $ Fn T (-> Unit) (:generics T)
            .start-delete-history! $ Fn T String (-> Unit) (:generics T)
            .cancel-delete-history! $ Fn T (-> Unit) (:generics T)
            .confirm-delete-history! $ Fn T String (-> Unit) (:generics T)
            .new-chat! $ Fn T (-> Unit) (:generics T)
            .choose-chat! $ Fn T String (-> Unit) (:generics T)
            .open-cache! $ Fn T (-> Unit) (:generics T)
            .close-cache! $ Fn T (-> Unit) (:generics T)
            .page-cached-doc! $ Fn T String Number (-> Unit) (:generics T)
            .is-same-target $ Fn T respo.dom/DomEvent
              -> $ JsNullish Bool
              :generics T
            .prevent-def! $ Fn T respo.dom/DomEvent (-> Unit) (:generics T)
          :ffi $ {} (:backend :js) (:kind :external-object)
            :names $ {} (:abort-task! |abortTask) (:cancel-delete-history! |cancelDeleteHistory) (:cancel-rename-history! |cancelRenameHistory) (:change-permission! |changePermission) (:choose-chat! |chooseChat) (:clear-documents! |clearDocuments) (:clear-logs! |clearLogs) (:close-cache! |closeCache) (:close-history! |closeHistory) (:close-settings! |closeSettings) (:confirm-delete-history! |confirmDeleteHistory) (:handle-composer-key-down! |handleComposerKeyDown) (:is-same-target |isSameTarget) (:jump-to-answer! |jumpToAnswer) (:latest! |latest) (:new-chat! |chooseChat) (:on-transcript-scroll! |onTranscriptScroll) (:open-cache! |openCache) (:open-history! |openHistory) (:open-settings! |openSettings) (:page-cached-doc! |pageCachedDoc) (:prevent-def! |preventDef) (:refresh! |refresh) (:reset-recall! |resetRecall) (:resolve-approval! |resolveApproval) (:run-debug-tool! |runDebugTool) (:save-settings! |saveSettings) (:send! |send) (:set-debug! |setDebug) (:set-draft! |setDraft) (:set-history-edit-draft! |setHistoryEditDraft) (:set-history-query! |setHistoryQuery) (:set-locale-pref! |setLocalePref) (:set-settings-base-url! |setSettingsBaseUrl) (:set-settings-model! |setSettingsModel) (:set-settings-provider! |setSettingsProvider) (:set-settings-token! |setSettingsToken) (:set-tool-input! |setToolInput) (:show-more-history! |showMoreHistory) (:start-delete-history! |startDeleteHistory) (:start-rename-history! |startRenameHistory) (:submit-rename-history! |submitRenameHistory) (:subscribe! |subscribe) (:toggle-locale! |toggleLocale) (:view-page! |viewPage)
          :schema $ quote Trait
        'b-get $ %{} 'CodeEntry
          :code $ quote $ defn b-get (obj k)
            let
                f $ js-cast getBool $ Fn JsObject String (-> Bool)
              f obj k
          :schema $ quote $ Fn JsObject String (-> Bool) (:features :js-ffi)
        'clamp-pct $ %{} 'CodeEntry
          :code $ quote $ defn clamp-pct (n)
            let
                f $ js-cast clampPct $ Fn Number (-> Number)
              f n
          :schema $ quote $ Fn Number (-> Number) (:features :js-ffi)
        'has-val? $ %{} 'CodeEntry
          :code $ quote $ defn has-val? (obj k)
            let
                f $ js-cast hasVal $ Fn JsObject String (-> Bool)
              f obj k
          :schema $ quote $ Fn JsObject String (-> Bool) (:features :js-ffi)
        'l-get $ %{} 'CodeEntry
          :code $ quote $ defn l-get (obj k)
            let
                f-list $ js-cast getList $ Fn JsObject String (-> JsObject)
                f-len $ js-cast listLen $ Fn JsObject (-> Number)
                f-at $ js-cast getAt $ Fn JsObject Number (-> JsObject)
                arr $ f-list obj k
              ->
                range $ f-len arr
                map $ fn (i) (f-at arr i)
          :schema $ quote $ Fn JsObject String
            -> $ List JsObject
            :features :js-ffi
        'l-list-get $ %{} 'CodeEntry
          :code $ quote $ defn l-list-get (obj k)
            let
                f-list $ js-cast getList $ Fn JsObject String (-> JsObject)
                f-len $ js-cast listLen $ Fn JsObject (-> Number)
                f-at $ js-cast getAt $ Fn JsObject Number (-> JsObject)
                outer $ f-list obj k
              ->
                range $ f-len outer
                map $ fn (i)
                  let
                      inner $ f-at outer i
                    ->
                      range $ f-len inner
                      map $ fn (j) (f-at inner j)
          :schema $ quote $ Fn JsObject String
            -> $ List $ List JsObject
            :features :js-ffi
        'l-rows-get $ %{} 'CodeEntry
          :code $ quote $ defn l-rows-get (obj k)
            let
                f-list $ js-cast getList $ Fn JsObject String (-> JsObject)
                f-len $ js-cast listLen $ Fn JsObject (-> Number)
                f-at $ js-cast getAt $ Fn JsObject Number (-> JsObject)
                rows $ f-list obj k
              ->
                range $ f-len rows
                map $ fn (r)
                  let
                      row $ f-at rows r
                    ->
                      range $ f-len row
                      map $ fn (c)
                        let
                            cell $ f-at row c
                          ->
                            range $ f-len cell
                            map $ fn (k2) (f-at cell k2)
          :schema $ quote $ Fn JsObject String
            -> $ List $ List (List JsObject)
            :features :js-ffi
        'l-str-get $ %{} 'CodeEntry
          :code $ quote $ defn l-str-get (obj k)
            let
                f-list $ js-cast getList $ Fn JsObject String (-> JsObject)
                f-len $ js-cast listLen $ Fn JsObject (-> Number)
                f-at $ js-cast getStrAt $ Fn JsObject Number (-> String)
                arr $ f-list obj k
              ->
                range $ f-len arr
                map $ fn (i) (f-at arr i)
          :schema $ quote $ Fn JsObject String
            -> $ List String
            :features :js-ffi
        'n-fixed $ %{} 'CodeEntry
          :code $ quote $ defn n-fixed (n d)
            let
                f $ js-cast numFixed $ Fn Number Number (-> String)
              f n d
          :schema $ quote $ Fn Number Number (-> String) (:features :js-ffi)
        'n-get $ %{} 'CodeEntry
          :code $ quote $ defn n-get (obj k)
            let
                f $ js-cast getNum $ Fn JsObject String (-> Number)
              f obj k
          :schema $ quote $ Fn JsObject String (-> Number) (:features :js-ffi)
        'n-round $ %{} 'CodeEntry
          :code $ quote $ defn n-round (n)
            let
                f $ js-cast numRound $ Fn Number (-> Number)
              f n
          :schema $ quote $ Fn Number (-> Number) (:features :js-ffi)
        'o-get $ %{} 'CodeEntry
          :code $ quote $ defn o-get (obj k)
            let
                f $ js-cast getObj $ Fn JsObject String (-> JsObject)
              f obj k
          :schema $ quote $ Fn JsObject String (-> JsObject) (:features :js-ffi)
        'prevent-def! $ %{} 'CodeEntry
          :code $ quote $ defn prevent-def! (ev)
            (sidechat-controller) .prevent-def! ev
            , &unit
          :schema $ quote $ Fn respo.dom/DomEvent (-> Unit) (:features :js-ffi)
        'raw-event $ %{} 'CodeEntry
          :code $ quote $ defn raw-event (e) (:event e)
          :schema $ quote $ Fn respo.schema/RespoEvent (-> respo.dom/DomEvent)
        's-get $ %{} 'CodeEntry
          :code $ quote $ defn s-get (obj k)
            let
                f $ js-cast getStr $ Fn JsObject String (-> String)
              f obj k
          :schema $ quote $ Fn JsObject String (-> String) (:features :js-ffi)
        's-slice $ %{} 'CodeEntry
          :code $ quote $ defn s-slice (s a b)
            let
                f $ js-cast strSlice $ Fn String Number Number (-> String)
              f s a b
          :schema $ quote $ Fn String Number Number (-> String) (:features :js-ffi)
        's-trim $ %{} 'CodeEntry
          :code $ quote $ defn s-trim (s)
            let
                f $ js-cast strTrim $ Fn String (-> String)
              f s
          :schema $ quote $ Fn String (-> String) (:features :js-ffi)
        'same-target? $ %{} 'CodeEntry
          :code $ quote $ defn same-target? (ev)
            not $ js-nullish? $
              sidechat-controller
              , .is-same-target ev
          :schema $ quote $ Fn respo.dom/DomEvent (-> Bool) (:features :js-ffi)
        'sidechat-controller $ %{} 'CodeEntry
          :code $ quote $ defn sidechat-controller () (js-cast controller SidechatController)
          :schema $ quote $ Fn (-> SidechatController) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.data $ :require
          |../src/sidechat-controller.ts :refer $ controller getStr getNum getBool hasVal getObj getList listLen getAt getStrAt strTrim strSlice numFixed numRound clampPct
    'app.dom $ %{} 'FileEntry
      :defs $ {}
        'article-el $ %{} 'CodeEntry
          :code $ quote $ defmacro article-el (props & children)
            quasiquote $ respo.core/create-element :article ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'b-el $ %{} 'CodeEntry
          :code $ quote $ defmacro b-el (props & children)
            quasiquote $ respo.core/create-element :b ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'br-el $ %{} 'CodeEntry
          :code $ quote $ defn br-el ()
            create-element :br $ {}
          :schema $ quote $ Fn (-> respo.schema/Element)
        'details-el $ %{} 'CodeEntry
          :code $ quote $ defmacro details-el (props & children)
            quasiquote $ respo.core/create-element :details ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'em-el $ %{} 'CodeEntry
          :code $ quote $ defmacro em-el (props & children)
            quasiquote $ respo.core/create-element :em ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'footer-el $ %{} 'CodeEntry
          :code $ quote $ defmacro footer-el (props & children)
            quasiquote $ respo.core/create-element :footer ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'form-el $ %{} 'CodeEntry
          :code $ quote $ defmacro form-el (props & children)
            quasiquote $ respo.core/create-element :form ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'header-el $ %{} 'CodeEntry
          :code $ quote $ defmacro header-el (props & children)
            quasiquote $ respo.core/create-element :header ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'i-el $ %{} 'CodeEntry
          :code $ quote $ defmacro i-el (props & children)
            quasiquote $ respo.core/create-element :i ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'label-el $ %{} 'CodeEntry
          :code $ quote $ defmacro label-el (props & children)
            quasiquote $ respo.core/create-element :label ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'main-el $ %{} 'CodeEntry
          :code $ quote $ defmacro main-el (props & children)
            quasiquote $ respo.core/create-element :main ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'nav-el $ %{} 'CodeEntry
          :code $ quote $ defmacro nav-el (props & children)
            quasiquote $ respo.core/create-element :nav ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'section-el $ %{} 'CodeEntry
          :code $ quote $ defmacro section-el (props & children)
            quasiquote $ respo.core/create-element :section ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'small-el $ %{} 'CodeEntry
          :code $ quote $ defmacro small-el (props & children)
            quasiquote $ respo.core/create-element :small ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'summary-el $ %{} 'CodeEntry
          :code $ quote $ defmacro summary-el (props & children)
            quasiquote $ respo.core/create-element :summary ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'table-el $ %{} 'CodeEntry
          :code $ quote $ defmacro table-el (props & children)
            quasiquote $ respo.core/create-element :table ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
        'thead-el $ %{} 'CodeEntry
          :code $ quote $ defmacro thead-el (props & children)
            quasiquote $ respo.core/create-element :thead ~props ~@children
          :schema $ quote $ Macro Syntax (& Syntax)
            -> $ Expr respo.schema/Element
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.dom $ :require
          respo.core :refer $ create-element
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*snapshot $ %{} 'CodeEntry
          :code $ quote $ defref *snapshot None
          :schema $ quote $ Ref (Option JsObject)
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store (app.types/Store :tick 0)
          :schema $ quote $ Ref app.types/Store
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *store $ app.types/Store :tick $ + 1 (:tick @*store)
            render-app!
            , &unit
          :schema $ quote $ Fn app.types/Op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            (sidechat-controller) .subscribe! $ fn (snap)
              fn-type $ Fn JsObject (-> Unit) (:features :io :state)
              reset! *snapshot $ Some snap
              render-app!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            match (respo.ffi.browser/query-selector |#root)
              (:some el) el
              (:none) (raise "|Missing #root mount target")
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!) (render-app!) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            match @*snapshot
              (:some snap)
                render-with! (mount-target)
                  fn () $ comp-container snap
                  , dispatch!
              (:none) &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.data :refer $ sidechat-controller
    'app.types $ %{} 'FileEntry
      :defs $ {}
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op (:sync)
          :schema $ quote EnumDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store (:tick Number)
          :schema $ quote StructDef
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.types
