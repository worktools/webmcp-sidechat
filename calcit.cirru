
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {}
    :default $ {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.types/Op
  :files $ {}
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
    'app.dom $ %{} 'FileEntry
      :defs $ {}
        'article-el $ %{} 'CodeEntry
          :code $ quote $ defn article-el (props & children)
            create-element-list :article props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'b-el $ %{} 'CodeEntry
          :code $ quote $ defn b-el (props & children)
            create-element-list :b props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'br-el $ %{} 'CodeEntry
          :code $ quote $ defn br-el ()
            create-element :br ({})
          :schema $ quote $ Fn (-> respo.schema/Element)
        'del-el $ %{} 'CodeEntry
          :code $ quote $ defn del-el (props & children)
            create-element-list :del props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'details-el $ %{} 'CodeEntry
          :code $ quote $ defn details-el (props & children)
            create-element-list :details props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'em-el $ %{} 'CodeEntry
          :code $ quote $ defn em-el (props & children)
            create-element-list :em props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'footer-el $ %{} 'CodeEntry
          :code $ quote $ defn footer-el (props & children)
            create-element-list :footer props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'form-el $ %{} 'CodeEntry
          :code $ quote $ defn form-el (props & children)
            create-element-list :form props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'header-el $ %{} 'CodeEntry
          :code $ quote $ defn header-el (props & children)
            create-element-list :header props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'i-el $ %{} 'CodeEntry
          :code $ quote $ defn i-el (props & children)
            create-element-list :i props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'label-el $ %{} 'CodeEntry
          :code $ quote $ defn label-el (props & children)
            create-element-list :label props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'main-el $ %{} 'CodeEntry
          :code $ quote $ defn main-el (props & children)
            create-element-list :main props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'nav-el $ %{} 'CodeEntry
          :code $ quote $ defn nav-el (props & children)
            create-element-list :nav props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'section-el $ %{} 'CodeEntry
          :code $ quote $ defn section-el (props & children)
            create-element-list :section props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'small-el $ %{} 'CodeEntry
          :code $ quote $ defn small-el (props & children)
            create-element-list :small props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'summary-el $ %{} 'CodeEntry
          :code $ quote $ defn summary-el (props & children)
            create-element-list :summary props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'table-el $ %{} 'CodeEntry
          :code $ quote $ defn table-el (props & children)
            create-element-list :table props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'tbody-el $ %{} 'CodeEntry
          :code $ quote $ defn tbody-el (props & children)
            create-element-list :tbody props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'td-el $ %{} 'CodeEntry
          :code $ quote $ defn td-el (props & children)
            create-element-list :td props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'th-el $ %{} 'CodeEntry
          :code $ quote $ defn th-el (props & children)
            create-element-list :th props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'thead-el $ %{} 'CodeEntry
          :code $ quote $ defn thead-el (props & children)
            create-element-list :thead props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'tr-el $ %{} 'CodeEntry
          :code $ quote $ defn tr-el (props & children)
            create-element-list :tr props children
          :schema $ quote $ Fn Dynamic (& Dynamic) (-> respo.schema/Element) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.dom $ :require
          respo.core :refer $ create-element create-element-list
    'app.comp.icons $ %{} 'FileEntry
      :defs $ {}
        'icon-svg $ %{} 'CodeEntry
          :code $ quote $ defn icon-svg (body & opts)
            let
                cls $ if (empty? opts) |icon-wrap (str "|icon-wrap " (first opts))
              span $ {} (:class-name cls)
                :innerHTML $ str "|<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"17\" height=\"17\" viewBox=\"0 0 24 24\" fill=\"none\" stroke=\"currentColor\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\">" body "|</svg>"
          :schema $ quote $ Fn String (& String) (-> respo.schema/Element)
        'icon-arrow-up $ %{} 'CodeEntry
          :code $ quote $ defn icon-arrow-up ()
            icon-svg "|<path d=\"m5 12 7-7 7 7\"/><path d=\"M12 19V5\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-arrow-up-right $ %{} 'CodeEntry
          :code $ quote $ defn icon-arrow-up-right ()
            icon-svg "|<path d=\"M7 7h10v10\"/><path d=\"M7 17 17 7\"/>" |icon-end
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-audio-lines $ %{} 'CodeEntry
          :code $ quote $ defn icon-audio-lines ()
            icon-svg "|<path d=\"M2 10v3\"/><path d=\"M6 6v11\"/><path d=\"M10 3v18\"/><path d=\"M14 8v7\"/><path d=\"M18 5v13\"/><path d=\"M22 10v3\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-blocks $ %{} 'CodeEntry
          :code $ quote $ defn icon-blocks ()
            icon-svg "|<rect width=\"7\" height=\"7\" x=\"14\" y=\"3\" rx=\"1\"/><path d=\"M10 21V8a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-5a1 1 0 0 0-1-1H3\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-check $ %{} 'CodeEntry
          :code $ quote $ defn icon-check ()
            icon-svg "|<path d=\"M20 6 9 17l-5-5\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-chevron-down $ %{} 'CodeEntry
          :code $ quote $ defn icon-chevron-down (& opts)
            if (empty? opts)
              icon-svg "|<path d=\"m6 9 6 6 6-6\"/>"
              icon-svg "|<path d=\"m6 9 6 6 6-6\"/>" (first opts)
          :schema $ quote $ Fn (& String) (-> respo.schema/Element)
        'icon-database $ %{} 'CodeEntry
          :code $ quote $ defn icon-database ()
            icon-svg "|<ellipse cx=\"12\" cy=\"5\" rx=\"9\" ry=\"3\"/><path d=\"M3 5V19A9 3 0 0 0 21 19V5\"/><path d=\"M3 12A9 3 0 0 0 21 12\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-globe $ %{} 'CodeEntry
          :code $ quote $ defn icon-globe ()
            icon-svg "|<circle cx=\"12\" cy=\"12\" r=\"10\"/><path d=\"M12 2a14.5 14.5 0 0 0 0 20 14.5 14.5 0 0 0 0-20\"/><path d=\"M2 12h20\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-history $ %{} 'CodeEntry
          :code $ quote $ defn icon-history ()
            icon-svg "|<path d=\"M3 12a9 9 0 1 0 9-9 9.75 9.75 0 0 0-6.74 2.74L3 8\"/><path d=\"M3 3v5h5\"/><path d=\"M12 7v5l4 2\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-key-round $ %{} 'CodeEntry
          :code $ quote $ defn icon-key-round ()
            icon-svg "|<path d=\"M2.586 17.414A2 2 0 0 0 2 18.828V21a1 1 0 0 0 1 1h3a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h1a1 1 0 0 0 1-1v-1a1 1 0 0 1 1-1h.172a2 2 0 0 0 1.414-.586l.814-.814a6.5 6.5 0 1 0-4-4z\"/><circle cx=\"16.5\" cy=\"7.5\" r=\".5\" fill=\"currentColor\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-messages $ %{} 'CodeEntry
          :code $ quote $ defn icon-messages ()
            icon-svg "|<path d=\"M14 9a2 2 0 0 1-2 2H6l-4 4V4a2 2 0 0 1 2-2h8a2 2 0 0 1 2 2z\"/><path d=\"M18 9h2a2 2 0 0 1 2 2v11l-4-4h-6a2 2 0 0 1-2-2v-1\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-pencil $ %{} 'CodeEntry
          :code $ quote $ defn icon-pencil ()
            icon-svg "|<path d=\"M21.174 6.812a1 1 0 0 0-3.986-3.987L3.842 16.174a2 2 0 0 0-.5.83l-1.321 4.352a.5.5 0 0 0 .623.622l4.353-1.32a2 2 0 0 0 .83-.497z\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-play $ %{} 'CodeEntry
          :code $ quote $ defn icon-play ()
            icon-svg "|<polygon points=\"6 3 20 12 6 21 6 3\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-plug-zap $ %{} 'CodeEntry
          :code $ quote $ defn icon-plug-zap ()
            icon-svg "|<path d=\"M6.3 20.3a2.4 2.4 0 0 0 3.4 0L12 18l-6-6-2.3 2.3a2.4 2.4 0 0 0 0 3.4Z\"/><path d=\"m2 22 3-3\"/><path d=\"M7.5 13.5 10 11\"/><path d=\"M10.5 16.5 13 14\"/><path d=\"m18 3-4 4h6l-4 4\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-plus $ %{} 'CodeEntry
          :code $ quote $ defn icon-plus ()
            icon-svg "|<path d=\"M5 12h14\"/><path d=\"M12 5v14\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-refresh $ %{} 'CodeEntry
          :code $ quote $ defn icon-refresh ()
            icon-svg "|<path d=\"M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8\"/><path d=\"M21 3v5h-5\"/><path d=\"M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16\"/><path d=\"M8 16H3v5\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-settings $ %{} 'CodeEntry
          :code $ quote $ defn icon-settings ()
            icon-svg "|<path d=\"M20 7h-9\"/><path d=\"M14 17H5\"/><circle cx=\"17\" cy=\"17\" r=\"3\"/><circle cx=\"7\" cy=\"7\" r=\"3\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-square $ %{} 'CodeEntry
          :code $ quote $ defn icon-square ()
            icon-svg "|<rect width=\"16\" height=\"16\" x=\"4\" y=\"4\" rx=\"2\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-trash $ %{} 'CodeEntry
          :code $ quote $ defn icon-trash ()
            icon-svg "|<path d=\"M3 6h18\"/><path d=\"M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6\"/><path d=\"M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
        'icon-x $ %{} 'CodeEntry
          :code $ quote $ defn icon-x ()
            icon-svg "|<path d=\"M18 6 6 18\"/><path d=\"m6 6 12 12\"/>"
          :schema $ quote $ Fn (-> respo.schema/Element)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.icons $ :require
          respo.core :refer $ span
    'app.comp.ui $ %{} 'FileEntry
      :defs $ {}
        'comp-alert $ %{} 'CodeEntry
          :code $ quote $ defn comp-alert (kind title description)
            let
                cls $ str "|ui-alert " (or kind |info)
              div ({} (:class-name cls))
                div ({} (:class-name |ui-alert-title)) (<> title)
                when (and (some? description) (not= description |))
                  div ({} (:class-name |ui-alert-desc)) (<> description)
          :schema $ quote $ Fn Dynamic String Dynamic (-> respo.schema/Element) (:open :decode)
        'comp-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-card (pad-14? & children)
            create-element-list :div
              {} $ :class-name (if pad-14? "|ui-card pad-14" |ui-card)
              , children
          :schema $ quote $ Fn Bool (& Dynamic) (-> respo.schema/Element) (:open :decode)
        'comp-descriptions $ %{} 'CodeEntry
          :code $ quote $ defn comp-descriptions (title items)
            div ({} (:class-name |ui-descriptions))
              when (and (some? title) (not= title |))
                div ({} (:class-name |ui-descriptions-title)) (<> title)
              create-list-element :div ({} (:class-name |ui-descriptions-list))
                -> items $ map-indexed $ fn (idx item)
                  [] idx $ div ({} (:class-name |ui-descriptions-row))
                    span ({} (:class-name |ui-descriptions-label)) (<> (str (get item |label)))
                    span ({} (:class-name |ui-descriptions-value)) (<> (str (get item |value)))
          :schema $ quote $ Fn Dynamic Dynamic (-> respo.schema/Element) (:open :decode)
        'comp-metric-grid $ %{} 'CodeEntry
          :code $ quote $ defn comp-metric-grid (items)
            div ({} (:class-name |legoMetricGrid))
              create-list-element :div ({} (:class-name |ui-metric-grid))
                -> items $ map-indexed $ fn (idx item)
                  let
                      desc $ get item |description
                    [] idx $ div ({} (:class-name |ui-metric-item))
                      span ({} (:class-name |ui-metric-label)) (<> (str (get item |label)))
                      span ({} (:class-name |ui-metric-value)) (<> (str (get item |value)))
                      when (and (some? desc) (not= desc |))
                        span ({} (:class-name |ui-metric-desc)) (<> (str desc))
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
        'comp-progress $ %{} 'CodeEntry
          :code $ quote $ defn comp-progress (percent show-text? thin?)
            let
                clamped $ max 0 (min 100 (or percent 0))
                cls $ if thin? "|ui-progress thin" |ui-progress
              div ({} (:class-name cls))
                div ({} (:class-name |ui-progress-track))
                  div $ {} (:class-name |ui-progress-bar)
                    :style $ {} (:width (str clamped |%))
                when show-text?
                  span ({} (:class-name |ui-progress-text)) (<> (str clamped |%))
          :schema $ quote $ Fn Number Bool Bool (-> respo.schema/Element)
        'comp-statistic $ %{} 'CodeEntry
          :code $ quote $ defn comp-statistic (title value suffix percent)
            div ({} (:class-name |ui-statistic))
              div ({} (:class-name |ui-statistic-title)) (<> (str title))
              div ({} (:class-name |ui-statistic-value))
                span ({}) (<> (str value))
                when (and (some? suffix) (not= suffix |))
                  span ({} (:class-name |ui-statistic-suffix)) (<> (str suffix))
              when (some? percent)
                comp-progress percent true false
          :schema $ quote $ Fn Dynamic Dynamic Dynamic Dynamic (-> respo.schema/Element) (:open :decode)
        'comp-steps $ %{} 'CodeEntry
          :code $ quote $ defn comp-steps (current items)
            let
                cur $ or current 0
              create-list-element :div ({} (:class-name |ui-steps))
                -> items $ map-indexed $ fn (idx item)
                  let
                      cls $ cond
                        (< idx cur) "|ui-step done"
                        (= idx cur) "|ui-step current"
                        true |ui-step
                      desc $ get item |description
                    [] idx $ div ({} (:class-name cls))
                      span ({} (:class-name |ui-step-dot)) (<> (str (+ idx 1)))
                      div ({} (:class-name |ui-step-body))
                        div ({} (:class-name |ui-step-title)) (<> (str (get item |title)))
                        when (and (some? desc) (not= desc |))
                          div ({} (:class-name |ui-step-desc)) (<> (str desc))
          :schema $ quote $ Fn Dynamic Dynamic (-> respo.schema/Element) (:open :decode)
        'comp-tag $ %{} 'CodeEntry
          :code $ quote $ defn comp-tag (label success? status-dot?)
            let
                cls $ if success? "|ui-tag success" |ui-tag
              span ({} (:class-name cls))
                when status-dot?
                  span $ {} (:class-name |ui-tag-dot)
                <> label
          :schema $ quote $ Fn String Bool Bool (-> respo.schema/Element)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.ui $ :require
          respo.core :refer $ div span <> create-element-list create-list-element
    'app.comp.answer $ %{} 'FileEntry
      :defs $ {}
        'comp-answer $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-answer (blocks)
            div ({} (:class-name |markdown))
              render-blocks blocks
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:open :decode)
        'comp-lego-card $ %{} 'CodeEntry
          :code $ quote $ defn comp-lego-card (blocks)
            div ({} (:class-name |metric))
              comp-card false
                create-list-element :div ({} (:class-name |legoStack))
                  -> blocks $ map-indexed $ fn (idx blk)
                    [] idx $ render-lego-block blk
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
        'render-block $ %{} 'CodeEntry
          :code $ quote $ defn render-block (blk)
            let
                t $ get blk |type
              cond
                (= t |heading)
                  let
                      depth $ get blk |depth
                      tag $ cond (= depth 1) :h1 (= depth 2) :h2 (= depth 3) :h3 true :h4
                    create-list-element tag ({}) (render-inlines (get blk |children))
                (= t |paragraph)
                  create-list-element :p ({}) (render-inlines (get blk |children))
                (= t |blockquote)
                  blockquote ({}) (render-blocks (get blk |children))
                (= t |list)
                  let
                      ordered? $ get blk |ordered
                      task-list? $ get blk |taskList
                      tag $ if ordered? :ol :ul
                      props $ if task-list? ({} (:class-name |contains-task-list)) ({})
                    create-list-element tag props
                      -> (get blk |items) $ map-indexed $ fn (idx item)
                        let
                            checked $ get item |checked
                          [] idx $ li ({})
                            when (some? checked)
                              input $ {} (:type |checkbox) (:checked checked) (:disabled true)
                            render-blocks (get item |children)
                (= t |table)
                  div ({} (:class-name |tableScroll) (:tab-index 0))
                    table-el ({})
                      thead-el ({})
                        create-list-element :tr ({})
                          -> (get blk |header) $ map-indexed $ fn (idx cell)
                            [] idx $ create-list-element :th ({}) (render-inlines cell)
                      create-list-element :tbody ({})
                        -> (get blk |rows) $ map-indexed $ fn (r-idx row)
                          [] r-idx $ create-list-element :tr ({})
                            -> row $ map-indexed $ fn (c-idx cell)
                              [] c-idx $ create-list-element :td ({}) (render-inlines cell)
                (= t |code)
                  pre ({})
                    code ({}) (<> (str (get blk |text)))
                (= t |lego)
                  comp-lego-card (get blk |blocks)
                (= t |lego-loading)
                  small-el ({}) (<> |正在生成卡片…)
                (= t |hr)
                  hr ({})
                true $ div ({})
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
        'render-blocks $ %{} 'CodeEntry
          :code $ quote $ defn render-blocks (blocks)
            create-list-element :div ({})
              -> (or blocks ([])) $ map-indexed $ fn (idx blk)
                [] idx $ render-block blk
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
        'render-inline $ %{} 'CodeEntry
          :code $ quote $ defn render-inline (node)
            let
                t $ get node |type
              cond
                (= t |text) (<> (str (get node |text)))
                (= t |strong) (create-list-element :strong ({}) (render-inlines (get node |children)))
                (= t |em) (create-list-element :em ({}) (render-inlines (get node |children)))
                (= t |del) (create-list-element :del ({}) (render-inlines (get node |children)))
                (= t |codespan) (code ({}) (<> (str (get node |text))))
                (= t |br) (br-el)
                (= t |link)
                  create-list-element :a
                    {} (:href (str (get node |href))) (:target |_blank) (:rel |noreferrer)
                    render-inlines (get node |children)
                true $ span ({})
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
        'render-inlines $ %{} 'CodeEntry
          :code $ quote $ defn render-inlines (nodes)
            -> (or nodes ([])) $ map-indexed $ fn (idx node)
              [] idx $ render-inline node
          :schema $ quote $ Fn Dynamic (-> (List Dynamic)) (:open :decode)
        'render-lego-block $ %{} 'CodeEntry
          :code $ quote $ defn render-lego-block (blk)
            let
                t $ get blk |type
                props $ get blk |props
              cond
                (= t |Statistic)
                  comp-statistic (get props |title) (get props |value) (get props |suffix) (get props |percent)
                (= t |Progress)
                  comp-progress (get props |percent) true false
                (= t |MetricGrid)
                  comp-metric-grid (get props |items)
                (= t |Descriptions)
                  comp-descriptions (get props |title) (get props |items)
                (= t |Alert)
                  comp-alert (get props |type) (str (get props |title)) (get props |description)
                (= t |Steps)
                  comp-steps (get props |current) (get props |items)
                true $ div ({})
          :schema $ quote $ Fn Dynamic (-> respo.schema/Element) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.answer $ :require
          respo.core :refer $ defcomp div span pre code blockquote li input hr <> create-list-element
          app.dom :refer $ table-el thead-el tbody-el small-el br-el
          app.comp.ui :refer $ comp-card comp-statistic comp-progress comp-metric-grid comp-descriptions comp-alert comp-steps
    'app.comp.stats $ %{} 'FileEntry
      :defs $ {}
        'comp-stats $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-stats (m limit)
            let
                hit $ get m |hit
                miss $ get m |miss
                total-cache $ + hit miss
                pct $ if (> total-cache 0)
                  str (.!toFixed (* 100 (/ hit total-cache)) 1) |%
                  , |未提供
                secs $ .!toFixed (/ (get m |ms) 1000) 1
                reported $ get m |reported
                requests $ get m |requests
                cache-reports $ get m |cacheReports
                estimate $ get m |estimate
                tools $ get m |tools
                first-ms $ get m |first
                bar-pct $ min 100 (js/Math.round (* 100 (/ estimate limit)))
              details-el ({} (:class-name |stats))
                summary-el ({})
                  <> $ str "|本次任务 · " requests "| 次请求 · " secs "| 秒"
                  icon-chevron-down |icon-end
                div ({})
                  <> $ str "|工具 " tools "| 次 · 重试 " (get m |retries) "| 次"
                    if (> first-ms 0) (str "| · 首段文本 " first-ms "| ms") |
                when (> reported 0)
                  comp-metric-grid $ []
                    {} (|label "|输入 Token") (|value (get m |input))
                    {} (|label "|输出 Token") (|value (get m |output))
                div ({})
                  <> $ str "|用量上报 " reported |/ requests "| 次"
                div ({})
                  <> $ str "|缓存命中率 " pct |（ cache-reports |/ requests "| 次上报）"
                when (> cache-reports 0)
                  div ({})
                    <> $ str "|命中 " hit "| · 未命中 " miss "| Token"
                div ({})
                  <> $ str "|最近输入估算 " estimate "| / " limit "| Token"
                div ({})
                  comp-progress bar-pct false true
                  <> $ str "|压缩 " (get m |compacted) "| 轮 · 裁剪 " (get m |trimmed) "| 条结果"
                  when (> tools 0)
                    div ({})
                      <> $ str "|工具结果估算 " (get m |rawToolTokens) "| → " (get m |sentToolTokens) "| Token"
          :schema $ quote $ Fn Dynamic Number (-> respo.schema/Component) (:features :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.stats $ :require
          respo.core :refer $ defcomp div <>
          app.dom :refer $ details-el summary-el
          app.comp.icons :refer $ icon-chevron-down
          app.comp.ui :refer $ comp-metric-grid comp-progress
    'app.comp.debug $ %{} 'FileEntry
      :defs $ {}
        'comp-debug-panel $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-debug-panel (snap)
            let
                tools $ get snap |tools
                logs $ get snap |logs
                connected? $ get snap |connected
                page-error $ get snap |pageError
                disabled? $ or (get snap |busy) (get snap |manual)
              main-el ({} (:class-name |debug))
                comp-card true
                  div ({} (:class-name |row))
                    b-el ({}) (<> |页面工具)
                    button
                      {} (:type |button) (:title |重新检测)
                        :on-click $ fn (e d!) (.!refresh controller)
                      icon-refresh
                  small-el ({})
                    <> $ str (get snap |pageApi) "| · " (get snap |stamp) "| 自动检测"
                  when (not= page-error |)
                    comp-alert |info page-error nil
                  when (and connected? (empty? tools))
                    p ({}) (<> |当前页面尚未注册工具，注册后会自动显示。)
                  when (not (empty? tools))
                    p ({}) (<> |手动执行会直接操作网页，结果仅在本地显示。)
                create-list-element :div ({})
                  -> tools $ map $ fn (t)
                    [] (get t |key) (comp-debug-tool t disabled?)
                div ({} (:class-name |row))
                  b-el ({}) (<> (str "|调用记录 · " (count logs)))
                  button
                    {} (:type |button)
                      :on-click $ fn (e d!) (.!clearLogs controller)
                    <> |清空
                if (empty? logs)
                  small-el ({}) (<> |本页还没有调用记录)
                  create-list-element :div ({})
                    -> logs $ map-indexed $ fn (idx entry)
                      [] idx $ pre ({}) (<> entry)
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
        'comp-debug-tool $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-debug-tool (t disabled?)
            let
                t-key $ get t |key
                waiting? $ get t |waiting
                output $ get t |output
              details-el ({})
                summary-el ({})
                  icon-blocks
                  <> (get t |name)
                  icon-chevron-down |icon-end
                p ({}) (<> (get t |description))
                details-el ({})
                  summary-el ({})
                    <> "|查看 Schema "
                    icon-chevron-down |icon-end
                  pre ({}) (<> (get t |schemaPretty))
                label-el ({})
                  <> "|参数 · JSON"
                  textarea $ {} (:rows 5) (:spell-check false) (:value (get t |input))
                    :on-input $ fn (e d!) (.!setToolInput controller t-key (event-value e))
                button
                  {} (:type |button) (:class-name |primary) (:disabled (or disabled? waiting?))
                    :on-click $ fn (e d!) (.!runDebugTool controller t-key)
                  icon-play
                  <> $ if waiting? |执行中… |在页面执行
                when (not= output |)
                  pre ({}) (<> output)
          :schema $ quote $ Fn Dynamic Bool (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.debug $ :require
          respo.core :refer $ defcomp div p pre button textarea <> event-value create-list-element
          app.dom :refer $ main-el b-el small-el details-el summary-el label-el
          app.comp.icons :refer $ icon-refresh icon-blocks icon-chevron-down icon-play
          app.comp.ui :refer $ comp-card comp-alert
          |../src/sidechat-controller.ts :refer $ controller
    'app.comp.settings $ %{} 'FileEntry
      :defs $ {}
        'comp-settings-dialog $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-settings-dialog (snap)
            let
                p-id $ get snap |settingsProvider
                err $ get snap |settingsError
              div
                {} (:class-name |overlay)
                  :on-click $ fn (e d!)
                    let
                        ev $ get e :event
                      when (= (.-target ev) (.-currentTarget ev))
                        .!closeSettings controller
                  :on-keydown $ fn (e d!)
                    when (= |Escape (:key (keyboard-info e)))
                      .!closeSettings controller
                form-el
                  {}
                    :on-submit $ fn (e d!)
                      .!preventDefault (get e :event)
                      .!saveSettings controller
                  header-el ({})
                    b-el ({}) (<> |模型设置)
                    button
                      {} (:type |button) (:title |关闭)
                        :on-click $ fn (e d!) (.!closeSettings controller)
                      icon-x
                  div ({} (:class-name |tabs))
                    button
                      {} (:type |button)
                        :class-name $ if (= p-id |official) |active |
                        :on-click $ fn (e d!) (.!setSettingsProvider controller |official)
                      <> "|DeepSeek 官方"
                    button
                      {} (:type |button)
                        :class-name $ if (= p-id |custom) |active |
                        :on-click $ fn (e d!) (.!setSettingsProvider controller |custom)
                      <> |自定义
                  when (= p-id |official)
                    div ({})
                      p ({})
                        comp-tag |推荐 true false
                        <> "| 官方直连接口"
                      p ({})
                        <> $ str (get snap |settingsBuiltInName) "| · " (get snap |settingsBuiltInId)
                      code ({}) (<> (get snap |settingsBuiltInEndpoint))
                  when (= p-id |custom)
                    div ({})
                      p ({}) (<> "|支持 OpenAI 兼容的 Chat Completions 接口。模型 ID 由服务商提供。")
                      label-el ({})
                        <> "|Base URL"
                        input $ {}
                          :value $ get snap |settingsBaseUrl
                          :placeholder |https://api.example.com/v1
                          :on-input $ fn (e d!) (.!setSettingsBaseUrl controller (event-value e))
                      label-el ({})
                        <> "|模型 ID"
                        input $ {}
                          :value $ get snap |settingsModel
                          :placeholder "|例如 qwen-plus"
                          :on-input $ fn (e d!) (.!setSettingsModel controller (event-value e))
                  label-el ({})
                    <> $ if (= p-id |custom) "|API Key" "|访问 Token"
                    input $ {} (:type |password) (:auto-complete |off)
                      :placeholder $ if (= p-id |official) "|输入 DeepSeek API Key" "|输入 API Key"
                      :value $ get snap |settingsToken
                      :on-input $ fn (e d!) (.!setSettingsToken controller (event-value e))
                  small-el ({})
                    <> "|API Key 按服务分别保存在本机扩展存储中，留空保存可删除。切换服务后开启新对话，原会话可从历史恢复。"
                  p ({})
                    <> "|发送消息时会附带当前页工具定义。调用后，工具结果将发给所选服务。请注意确认页面数据是否适合发送给所选模型。"
                  when (not= err |)
                    p ({} (:role |alert)) (<> err)
                  button ({} (:type |submit) (:class-name "|primary block"))
                    icon-check
                    <> |保存设置
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.settings $ :require
          respo.core :refer $ defcomp div p code button input <> event-value keyboard-info
          app.dom :refer $ form-el header-el b-el label-el small-el
          app.comp.icons :refer $ icon-x icon-check
          app.comp.ui :refer $ comp-tag
          |../src/sidechat-controller.ts :refer $ controller
    'app.comp.history $ %{} 'FileEntry
      :defs $ {}
        'comp-history-dialog $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-history-dialog (snap)
            let
                rows $ get snap |historyRows
                query $ get snap |historyQuery
                total-matches $ get snap |historyTotalMatches
                shown-count $ get snap |historyCount
                editing-id $ get snap |historyEditingId
                edit-draft $ get snap |historyEditDraft
                deleting-id $ get snap |historyDeletingId
              div
                {} (:class-name |overlay)
                  :on-click $ fn (e d!)
                    let
                        ev $ get e :event
                      when (= (.-target ev) (.-currentTarget ev))
                        .!closeHistory controller
                  :on-keydown $ fn (e d!)
                    when (= |Escape (:key (keyboard-info e)))
                      .!closeHistory controller
                form-el
                  {} (:class-name |history) (:role |dialog) (:aria-label |历史会话)
                    :on-submit $ fn (e d!)
                      .!preventDefault (get e :event)
                      .!submitRenameHistory controller
                  header-el ({})
                    b-el ({}) (<> |历史会话)
                    button
                      {} (:type |button)
                        :on-click $ fn (e d!) (.!chooseChat controller)
                      icon-plus
                      <> |新对话
                    button
                      {} (:type |button) (:title |关闭)
                        :on-click $ fn (e d!) (.!closeHistory controller)
                      icon-x
                  input $ {} (:auto-focus true) (:placeholder |搜索会话标题) (:value query)
                    :on-input $ fn (e d!) (.!setHistoryQuery controller (event-value e))
                  when (get snap |historyFailed)
                    small-el ({} (:role |alert)) (<> |无法读写本地历史，请检查存储空间。)
                  div ({} (:class-name |chatList))
                    when (empty? rows)
                      p ({}) (<> (if (= query |) |还没有历史会话 |没有匹配的会话))
                    create-list-element :div ({})
                      -> rows $ map $ fn (c)
                        let
                            cid $ get c |id
                            ctitle $ get c |title
                            active? $ get c |active
                          [] cid $ div
                            {} (:class-name |chatRow) (:aria-current (if active? |true |false))
                            cond
                              (= editing-id cid)
                                div ({} (:class-name |chatRow) (:style ({} (:flex 1) (:padding 0))))
                                  input $ {} (:aria-label |会话标题) (:auto-focus true) (:max-length 80) (:value edit-draft)
                                    :on-input $ fn (e d!) (.!setHistoryEditDraft controller (event-value e))
                                  button
                                    {} (:type |submit) (:title |保存标题) (:disabled (= (.!trim edit-draft) |))
                                    icon-check
                                  button
                                    {} (:type |button) (:title |取消)
                                      :on-click $ fn (e d!) (.!cancelRenameHistory controller)
                                    icon-x
                              (= deleting-id cid)
                                div ({} (:class-name |chatRow) (:style ({} (:flex 1) (:padding 0))))
                                  span ({})
                                    <> $ str |永久删除「 (.!slice ctitle 0 12) |」？
                                  button
                                    {} (:type |button) (:class-name |danger)
                                      :on-click $ fn (e d!) (.!confirmDeleteHistory controller cid)
                                    <> |确认删除
                                  button
                                    {} (:type |button)
                                      :on-click $ fn (e d!) (.!cancelDeleteHistory controller)
                                    <> |取消
                              true
                                div ({} (:class-name |chatRow) (:style ({} (:flex 1) (:padding 0))))
                                  button
                                    {} (:type |button) (:class-name |chatLink)
                                      :on-click $ fn (e d!) (.!chooseChat controller cid)
                                    span ({}) (<> ctitle)
                                    small-el ({})
                                      <> $ str (get c |providerLabel) "| · " (get c |updatedLabel) (if active? "| · 当前" |)
                                  button
                                    {} (:type |button) (:title |重命名)
                                      :on-click $ fn (e d!) (.!startRenameHistory controller cid ctitle)
                                    icon-pencil
                                  button
                                    {} (:type |button) (:title |删除会话)
                                      :on-click $ fn (e d!) (.!startDeleteHistory controller cid)
                                    icon-trash
                    when (> total-matches shown-count)
                      button
                        {} (:type |button) (:class-name |older)
                          :on-click $ fn (e d!) (.!showMoreHistory controller)
                        <> $ str |更多会话（还有 (- total-matches shown-count) "| 个）"
                  small-el ({}) (<> |仅保存在本机。恢复会话时将使用原来的模型服务。)
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.history $ :require
          respo.core :refer $ defcomp div span p button input <> event-value keyboard-info create-list-element
          app.dom :refer $ form-el header-el b-el small-el
          app.comp.icons :refer $ icon-plus icon-x icon-check icon-pencil icon-trash
          |../src/sidechat-controller.ts :refer $ controller
    'app.comp.cache $ %{} 'FileEntry
      :defs $ {}
        'comp-cache-dialog $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-cache-dialog (snap)
            let
                docs $ get snap |cachedDocs
              div
                {} (:class-name |overlay)
                  :on-click $ fn (e d!)
                    let
                        ev $ get e :event
                      when (= (.-target ev) (.-currentTarget ev))
                        .!closeCache controller
                  :on-keydown $ fn (e d!)
                    when (= |Escape (:key (keyboard-info e)))
                      .!closeCache controller
                form-el
                  {} (:class-name "|history cacheDialog") (:role |dialog) (:aria-label |本地文档缓存)
                    :on-submit $ fn (e d!) (.!preventDefault (get e :event))
                  header-el ({})
                    b-el ({}) (<> |本地文档缓存)
                    button
                      {} (:type |button) (:title |关闭缓存面板) (:auto-focus true)
                        :on-click $ fn (e d!) (.!closeCache controller)
                      icon-x
                  small-el ({}) (<> "|仅存在当前侧栏内存中。切换网页或会话时清理，单条缓存最多保留 20 分钟。")
                  div ({} (:class-name |chatList))
                    when (empty? docs)
                      p ({}) (<> |暂无缓存)
                    create-list-element :div ({})
                      -> docs $ map $ fn (doc)
                        [] (get doc |id) (comp-cached-doc doc)
                  button
                    {} (:type |button) (:disabled (empty? docs))
                      :on-click $ fn (e d!) (.!clearDocuments controller)
                    <> |清空缓存
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
        'comp-cached-doc $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-cached-doc (doc)
            let
                doc-id $ get doc |id
                text-len $ count (get doc |text)
                p-size $ get doc |pageSize
              details-el ({})
                summary-el ({})
                  <> $ str (get doc |source) "| · " (get doc |lengthLabel) "| 字符"
                pre ({}) (<> (get doc |slice))
                when (> text-len p-size)
                  div ({} (:class-name |row))
                    button
                      {} (:type |button) (:disabled (not (get doc |hasPrev)))
                        :on-click $ fn (e d!) (.!pageCachedDoc controller doc-id -1)
                      <> |上一段
                    small-el ({}) (<> (get doc |rangeLabel))
                    button
                      {} (:type |button) (:disabled (not (get doc |hasNext)))
                        :on-click $ fn (e d!) (.!pageCachedDoc controller doc-id 1)
                      <> |下一段
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.cache $ :require
          respo.core :refer $ defcomp div p pre button <> keyboard-info create-list-element
          app.dom :refer $ form-el header-el b-el small-el details-el summary-el
          app.comp.icons :refer $ icon-x
          |../src/sidechat-controller.ts :refer $ controller
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (snap)
            let
                ready? $ get snap |ready
                storage-error $ get snap |storageError
                debug? $ get snap |debug
                busy? $ get snap |busy
                manual? $ get snap |manual
                connected? $ get snap |connected
                tools $ get snap |tools
                model-name $ get snap |modelName
                has-key? $ get snap |hasKey
                dest-changed? $ get snap |destinationChanged
                title $ get snap |title
                start $ get snap |start
                total $ get snap |total
                visible-count $ get snap |visibleCount
                page-size $ get snap |pageSize
                past? $ get snap |past
                away? $ get snap |away
                transcript $ get snap |transcript
                approval $ get snap |approval
                draft $ get snap |draft
                permission $ get snap |permission
                provider-label $ get snap |providerLabel
                stats $ get snap |stats
              if (not ready?)
                main-el ({}) (<> (if (= storage-error |) |正在恢复会话… storage-error))
                div ({} (:class-name |app-shell))
                  header-el ({} (:class-name |toolbar))
                    nav-el ({} (:class-name |tabs))
                      button
                        {} (:type |button) (:class-name (if debug? | |active))
                          :on-click $ fn (e d!) (.!setDebug controller false)
                        icon-messages
                        <> |对话
                      button
                        {} (:type |button) (:class-name (if debug? |active |))
                          :on-click $ fn (e d!) (.!setDebug controller true)
                        icon-blocks
                        <> "|WebMCP "
                        em-el ({}) (<> (str (count tools)))
                    button
                      {} (:type |button) (:title |历史会话)
                        :on-click $ fn (e d!) (.!openHistory controller)
                      icon-history
                    button
                      {} (:type |button) (:title |新对话)
                        :on-click $ fn (e d!) (.!chooseChat controller)
                      icon-plus
                    button
                      {} (:type |button) (:title |模型设置) (:disabled busy?)
                        :on-click $ fn (e d!) (.!openSettings controller)
                      icon-settings
                  when (not= storage-error |)
                    small-el ({} (:role |alert)) (<> storage-error)
                  button
                    {} (:type |button) (:class-name |site)
                      :on-click $ fn (e d!) (.!setDebug controller true)
                    icon-globe
                    span ({} (:class-name |site-host)) (<> (get snap |pageHost))
                    comp-tag (get snap |statusText) connected? true
                  if debug?
                    comp-debug-panel snap
                    div ({} (:style ({} (:display :flex) (:flex 1) (:flex-direction :column) (:min-height 0))))
                      main-el
                        {} (:class-name |transcript)
                          :on-scroll $ fn (e d!) (.!onTranscriptScroll controller (get e :event))
                        div ({} (:class-name |transcriptContent))
                          when dest-changed?
                            comp-alert |warning |此会话绑定了其他自定义地址或模型 |请恢复原配置，或新建会话后继续。
                          when (= 0 (get snap |linesCount))
                            div ({} (:class-name |welcome))
                              img $ {} (:class-name |welcomeIcon) (:src |/icons/128.png) (:alt |)
                              h1 ({}) (<> |今天想做什么？)
                              p ({})
                                <> $ str "|与 " model-name "| 对话，或通过 WebMCP"
                                br-el
                                <> |调用当前页面的工具。
                              when (not has-key?)
                                button
                                  {} (:type |button) (:class-name |primary)
                                    :on-click $ fn (e d!) (.!openSettings controller)
                                  icon-key-round
                                  <> |配置模型
                              div ({} (:class-name |suggestions))
                                when (> (count tools) 0)
                                  button
                                    {} (:type |button)
                                      :on-click $ fn (e d!) (.!send controller |介绍当前页面可用的工具和使用示例)
                                    <> |这个页面能做什么？
                                    icon-arrow-up-right
                                button
                                  {} (:type |button)
                                    :on-click $ fn (e d!) (.!send controller "|用简单的例子解释 WebMCP")
                                  <> "|用例子解释 WebMCP"
                                  icon-arrow-up-right
                                button
                                  {} (:type |button)
                                    :on-click $ fn (e d!) (.!setDebug controller true)
                                  icon-plug-zap
                                  <> |检查页面工具
                                  icon-arrow-up-right
                          when (> start 0)
                            button
                              {} (:type |button) (:class-name |older)
                                :on-click $ fn (e d!) (.!viewPage controller (max 0 (- start page-size)) start)
                              <> $ str |查看更早的消息（还有 start "| 条）"
                          create-list-element :div ({})
                            -> transcript $ map $ fn (line)
                              let
                                  role $ get line |role
                                [] (get line |key)
                                  article-el ({} (:class-name role))
                                    if (= role |assistant)
                                      div ({})
                                        b-el ({})
                                          icon-audio-lines
                                          <> model-name
                                        comp-answer (get line |blocks)
                                      <> (get line |content)
                          when (and (not past?) busy? (nil? approval))
                            small-el ({} (:role |status)) (<> (get snap |progressStatus))
                          when (some? stats)
                            comp-stats stats (get snap |limit)
                        when (get snap |hasAnswer)
                          button
                            {} (:type |button) (:class-name |answerStart) (:title |跳到当前回复开头)
                              :on-click $ fn (e d!) (.!jumpToAnswer controller)
                            icon-arrow-up
                            <> |回复开头
                      when (or away? past?)
                        div ({} (:class-name |pageActions))
                          when past?
                            small-el ({}) (<> (str (+ start 1) |– (+ start visible-count) "| / " total))
                          when past?
                            button
                              {} (:type |button)
                                :on-click $ fn (e d!)
                                  let
                                      next-start $ + start visible-count
                                    .!viewPage controller next-start (min total (+ next-start page-size))
                              <> |下一页
                          button
                            {} (:type |button)
                              :on-click $ fn (e d!) (.!latest controller)
                            icon-chevron-down
                            <> |回到最新
                      when (some? approval)
                        section-el ({} (:class-name |confirm))
                          b-el ({}) (<> (str "|允许调用 " (get approval |toolName) |？))
                          pre ({}) (<> (get approval |argsPretty))
                          small-el ({})
                            <> $ str "|将在 " (get snap |pageHost) "| 执行，并把结果发给" provider-label |服务。
                          div ({} (:class-name |row))
                            button
                              {} (:type |button)
                                :on-click $ fn (e d!) (.!resolveApproval controller false)
                              <> |拒绝
                            button
                              {} (:type |button) (:class-name |primary)
                                :on-click $ fn (e d!) (.!resolveApproval controller true)
                              <> |允许一次
                      footer-el ({})
                        textarea $ {} (:rows 2)
                          :placeholder "|输入消息，Shift + Enter 换行"
                          :value draft
                          :title "|在开头按 ↑ 回看提问，↓ 返回草稿"
                          :on-click $ fn (e d!) (.!resetRecall controller)
                          :on-input $ fn (e d!) (.!setDraft controller (event-value e))
                          :on-keydown $ fn (e d!) (.!handleComposerKeyDown controller (get e :event))
                        when (get snap |showHint)
                          small-el ({} (:role |status) (:class-name |autoHint))
                            <> $ str |本页工具将自动执行，结果会发送至 provider-label |。
                        div ({} (:class-name "|row controls"))
                          button
                            {} (:type |button) (:class-name |provider)
                              :title $ str model-name "| · " provider-label
                              :disabled busy?
                              :on-click $ fn (e d!) (.!openSettings controller)
                            i-el ({} (:class-name (if has-key? |on |)))
                            span ({}) (<> (get snap |providerShortLabel))
                            icon-chevron-down
                          button
                            {} (:type |button) (:class-name |cacheButton) (:aria-label |本地文档缓存) (:title |本地文档缓存)
                              :on-click $ fn (e d!) (.!openCache controller)
                            icon-database
                          select
                            {} (:aria-label "|WebMCP 工具权限") (:data-mode permission)
                              :title $ if (= permission |auto)
                                str |本页工具将自动执行，结果会发送至 provider-label
                                , "|当前页面的 WebMCP 工具权限"
                              :value permission
                              :on-change $ fn (e d!) (.!changePermission controller (event-value e))
                            option ({} (:value |ask)) (<> |每次确认)
                            option ({} (:value |auto)) (<> |自动允许)
                            option ({} (:value |off)) (<> |关闭工具)
                          if busy?
                            button
                              {} (:type |button) (:title |停止) (:class-name |primary)
                                :on-click $ fn (e d!) (.!abortTask controller)
                              icon-square
                            button
                              {} (:type |button) (:title |发送) (:class-name |primary)
                                :disabled $ or (= (.!trim draft) |) manual? dest-changed?
                                :on-click $ fn (e d!) (.!send controller draft)
                              icon-arrow-up
                  when (get snap |cacheOpen)
                    comp-cache-dialog snap
                  when (get snap |historyOpen)
                    comp-history-dialog snap
                  when (get snap |settingsOpen)
                    comp-settings-dialog snap
          :schema $ quote $ Fn Dynamic (-> respo.schema/Component) (:features :io :js-ffi) (:open :decode)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo.core :refer $ defcomp div span p h1 img pre button textarea select option <> event-value create-list-element
          app.dom :refer $ header-el footer-el main-el nav-el article-el section-el small-el b-el em-el i-el br-el
          app.comp.icons :refer $ icon-messages icon-blocks icon-history icon-plus icon-settings icon-globe icon-key-round icon-arrow-up-right icon-plug-zap icon-audio-lines icon-arrow-up icon-chevron-down icon-database icon-square
          app.comp.ui :refer $ comp-tag comp-alert
          app.comp.answer :refer $ comp-answer
          app.comp.stats :refer $ comp-stats
          app.comp.debug :refer $ comp-debug-panel
          app.comp.settings :refer $ comp-settings-dialog
          app.comp.history :refer $ comp-history-dialog
          app.comp.cache :refer $ comp-cache-dialog
          |../src/sidechat-controller.ts :refer $ controller
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*snapshot $ %{} 'CodeEntry
          :code $ quote $ defref *snapshot ({})
          :schema $ quote $ Ref Dynamic
        '*store $ %{} 'CodeEntry
          :code $ quote $ defref *store (app.types/Store :tick 0)
          :schema $ quote $ Ref app.types/Store
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *store (app.types/Store :tick (+ 1 (:tick @*store)))
            render-app!
            , &unit
          :schema $ quote $ Fn app.types/Op (-> Unit) (:features :io :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            .!subscribe controller $ fn (snap)
              reset! *snapshot (to-calcit-data snap)
              render-app!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ defn mount-target ()
            .unwrap $ respo.ffi.browser/query-selector |#root
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            clear-cache!
            render-app!
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*snapshot
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          |../src/sidechat-controller.ts :refer $ controller
