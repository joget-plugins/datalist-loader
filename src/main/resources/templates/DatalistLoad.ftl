<div class="form-cell" ${elementMetaData!}>
    <div class="form-cell-value" style="width: 100% !important; float: none;">
        <div id="${element.properties.id!}_before"></div>
        <iframe height="300px" width="100%" id="${element.properties.id!}" 
            src="${iframeSrc!}"
            frameborder="0" border="0" cellspacing="0"
            style="border-style: none; width: 100% !important;"
            class="form-element"
        ></iframe>
        <div id="${element.properties.id!}_after"></div>
    </div>
</div>

<script>
$(function() {
    const HEIGHT_PADDING = 5;
    const isReadonly = "${element.properties.readonly!}" === "true";
    let showActionsOnReadonly = "${element.properties.showActionsOnReadonly!}" === "true";
    const $iframe = $("#${element.properties.id!}");
    const iframe = $iframe.get(0);

    let resizeObserver = null;
    let mutationObserver = null;
    let rafId = null;

    // Safely reach the iframe document; returns null if inaccessible (cross-origin, not loaded yet).
    function getIframeDocument() {
        try {
            const doc = iframe.contentWindow && iframe.contentWindow.document;
            return doc || null;
        } catch (e) {
            return null;
        }
    }

    // Resize the iframe to fit its content. Safe to call at any time.
    //
    // We must measure the INTRINSIC content height, independent of the iframe's
    // current height. Measuring documentElement.scrollHeight (or the body when it
    // has min-height:100vh / height:100%, as Joget datalist containers do) feeds
    // the current viewport height back into the measurement: taller iframe -> 100vh
    // grows -> measured height grows -> iframe grows again. That one-way feedback
    // is why stacked iframes each end up progressively taller than their content.
    //
    // Collapsing the iframe to 0 first removes the viewport contribution, so
    // body.scrollHeight reports the true content height. Both writes happen in one
    // synchronous pass, so the ResizeObserver coalesces them (no flicker, no loop).
    function resizeIframe() {
        // Do not fight the maximized (fullscreen) style.
        if ($iframe.hasClass("maxsize")) {
            return;
        }
        const doc = getIframeDocument();
        if (!doc || !doc.body) {
            return;
        }
        iframe.style.height = "0px";
        const contentHeight = doc.body.scrollHeight; // forces reflow at collapsed size
        iframe.style.height = Math.max(0, Math.ceil(contentHeight + HEIGHT_PADDING)) + "px";
    }

    // Inject a persistent stylesheet into the iframe once. Using CSS (rather than
    // one-shot DOM edits) means the rules keep applying to rows rendered later by
    // the datalist (async load, pagination, filtering) with no timing races.
    function injectStyles(doc) {
        const STYLE_ID = "datalist-loader-styles";
        if (!doc.head || doc.getElementById(STYLE_ID)) {
            return;
        }
        // Force white background and remove the datalist's default page padding.
        // min-height:0 stops the datalist body being stretched to the viewport
        // (min-height:100vh), which would otherwise inflate the height measurement.
        let css = ""
            + "html, body { background: #fff !important; min-height: 0 !important; height: auto !important; }"
            + "[class*=container-fluid] {"
            + "  background: #fff !important;"
            + "  padding-top: 0 !important; padding-bottom: 0 !important;"
            + "  padding-left: 0 !important; padding-right: 0 !important;"
            + "}";
        // Hide action buttons in readonly mode (unless explicitly allowed).
        if (isReadonly && !showActionsOnReadonly) {
            css += ".row_action, .datalist-body-content .actions { display: none !important; }";
        }
        if ("${blurOverlay!}" === "true") {
            css += ".ui-widget-overlay {"
                + "  background: #0000008f !important;"
                + "  opacity: 1 !important;"
                + "  backdrop-filter: blur(6px);"
                + "}";
        }
        const style = doc.createElement("style");
        style.id = STYLE_ID;
        style.textContent = css;
        doc.head.appendChild(style);
    }

    // Coalesce bursts of resize requests into one per frame.
    function scheduleResize() {
        if (rafId) {
            return;
        }
        rafId = requestAnimationFrame(function() {
            rafId = null;
            resizeIframe();
        });
    }

    // Keep the iframe height in sync with its content across all later changes.
    function watchContent(iframeDOM) {
        const target = iframeDOM.body;
        if (!target) {
            return;
        }
        if (window.ResizeObserver) {
            // Fires on any content-box change: added/removed rows, pagination,
            // filtering, row expand/collapse, CSS-driven reflow.
            if (resizeObserver) {
                resizeObserver.disconnect();
            }
            resizeObserver = new ResizeObserver(scheduleResize);
            resizeObserver.observe(target);
        } else {
            // Fallback for environments without ResizeObserver.
            if (mutationObserver) {
                mutationObserver.disconnect();
            }
            mutationObserver = new MutationObserver(scheduleResize);
            mutationObserver.observe(target, { childList: true, subtree: true, attributes: true });
        }

        // Late layout shifts: images/fonts finishing, and inner window load.
        $(target).find('img').each(function() {
            if (!this.complete) {
                $(this).on('load error', scheduleResize);
            }
        });
        try {
            $(iframeDOM.defaultView).on('load', scheduleResize);
        } catch (e) { /* ignore */ }
    }

    let initializedDoc = null;

    function initIframe() {
        const iframeDOM = getIframeDocument();
        if (!iframeDOM) {
            // Cross-origin or not yet accessible: keep default height, skip DOM ops.
            return;
        }
        // Guard against running twice for the same loaded document (load event
        // plus the already-loaded fallback below). A real reload swaps the
        // document object, so this still re-initialises on navigation.
        if (initializedDoc === iframeDOM) {
            return;
        }
        initializedDoc = iframeDOM;

        const iframeUrl = new URL($iframe.attr("src"), window.location.origin);
        showActionsOnReadonly = showActionsOnReadonly || iframeUrl.searchParams.get("showActionsOnReadonly") === "true";

        injectStyles(iframeDOM);
        $iframe.trigger('datalistLoad', {iframeDOM});

        UI.maxIframe = function(id) {
            if (id !== "" && $("iframe#" + id).length > 0) {
                let innerIframe = $("iframe#" + id);
                $(innerIframe).trigger("iframe-ui-maxsize");
                if ($(innerIframe)[0].hasAttribute("frameBorder")) {
                    $(innerIframe).data("frameBorder", $(innerIframe).attr("frameBorder"));
                }
                $(innerIframe).attr("frameBorder", 0);
                $(innerIframe).data("style", $(innerIframe).attr("style"));
                $(innerIframe).addClass("maxsize");
                $(innerIframe).attr("style", "position:fixed; top:0; left:0; width: 100vw;height: 100vh; margin:0; padding:0; z-index: 9999999;");
            }
        }
        UI.restoreIframe = function(id) {
            if (id !== "" && $("iframe#" + id).length > 0) {
                let innerIframe = $("iframe#" + id);
                var style = $iframe.data("style");
                if (style === null || style === undefined) {
                    style = "";
                }
                $(innerIframe).attr("style", style);
                $(innerIframe).removeAttr("frameBorder");
                if ($(innerIframe).data("frameBorder") !== undefined) {
                    $(innerIframe).attr("frameBorder", $(innerIframe).data("frameBorder"));
                }
                $(innerIframe).removeClass("maxsize");
                $(innerIframe).css({width: '100%'});
                $(innerIframe).trigger("iframe-ui-restore");
                // Recompute the fitted height after leaving fullscreen.
                scheduleResize();
            }
        }

        // Initial fit, then keep it in sync with any later content/layout change.
        scheduleResize();
        watchContent(iframeDOM);
    }

    $iframe.on("load", initIframe);

    // Race guard: the iframe may have finished loading before this handler was
    // bound (jQuery ready fires after a cached/fast iframe load), so the "load"
    // event would never arrive. Initialise now if it is already complete.
    try {
        const readyDoc = getIframeDocument();
        if (readyDoc && readyDoc.readyState === "complete" && readyDoc.body && readyDoc.body.children.length > 0) {
            initIframe();
        }
    } catch (e) { /* ignore */ }

    // Outer page width changes reflow the inner content and can change its height.
    $(window).on('resize', scheduleResize);
    // Preserve existing custom hooks from host forms.
    $iframe.on("jsection:show form-stepper:show", scheduleResize);
})
</script>