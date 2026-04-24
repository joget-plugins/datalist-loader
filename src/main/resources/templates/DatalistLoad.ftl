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
    const isReadonly = "${element.properties.readonly!}" === "true";
    let showActionsOnReadonly = "${element.properties.showActionsOnReadonly!}" === "true";
    const $iframe = $("#${element.properties.id!}");
    const iframe = $iframe.get(0);
    $iframe.on("load", () => {
        const iframeDOM = iframe.contentWindow.document;
        const iframeUrl = new URL($iframe.attr("src"), window.location.origin);
        showActionsOnReadonly = showActionsOnReadonly || iframeUrl.searchParams.get("showActionsOnReadonly") === "true";
        setTimeout(()=> {
            $(iframeDOM).find('html').addClass('bg-white');
            $(iframeDOM).find('[class*=container-fluid]').css({background: 'white'});
            $(iframeDOM).find('[class*=container-fluid]').removeClass('py-4');
            $(iframeDOM).find('[class*=container-fluid]').addClass('px-0');
            iframe.height = (iframeDOM.body.getBoundingClientRect().height + 50) + 'px';
            if (isReadonly && !showActionsOnReadonly) {
                $(iframeDOM).find('.row_action').remove();
                $(iframeDOM).find('.datalist-body-content').find('.actions').remove();
            }
            $iframe.trigger('datalistLoad', {iframeDOM});

            if ("${blurOverlay!}" === "true") {
                $(iframeDOM).find('head').append(`
                    <style>
                        .ui-widget-overlay {
                            background: #0000008f !important;
                            opacity: 1 !important;
                            backdrop-filter: blur(6px);
                        }
                    </style>
                `);
            }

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
                }
            }
        }, 500);

        $iframe.on("jsection:show", function() {
            iframe.height = (iframeDOM.body.getBoundingClientRect().height + 50) + 'px';
        });
        $iframe.on("form-stepper:show", function() {
            iframe.height = (iframeDOM.body.getBoundingClientRect().height + 50) + 'px';
        });
    });

})
</script>

<style>
    .bg-white {
        background: white !important;
    }
</style>