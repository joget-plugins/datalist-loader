<div class="form-cell" ${elementMetaData!}>
    <div class="form-cell-value" style="width: 100% !important; float: none;">
        <div id="${element.properties.id!}_before"></div>
        <iframe height="300px" id="${element.properties.id!}" 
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
    const $iframe = $("#${element.properties.id!}");
    const iframe = $iframe.get(0);
    $iframe.on("load", function() {
        const iframeDOM = iframe.contentWindow.document;
        $(iframeDOM).find('html').addClass('bg-white');
        $(iframeDOM).find('[class*=container-fluid]').css({background: 'white'});
        $(iframeDOM).find('[class*=container-fluid]').removeClass('py-4');
        $(iframeDOM).find('[class*=container-fluid]').addClass('px-0');
        iframe.height = (iframeDOM.body.getBoundingClientRect().height + 50) + 'px';
        if (isReadonly) {
            $(iframeDOM).find('.row_action').remove();
            $(iframeDOM).find('.datalist-body-content').find('.actions').remove();
        }
        $iframe.trigger('datalistLoad', {iframeDOM});

        UI.maxIframe = function(id) {
            if (id !== "" && $("iframe#" + id).length > 0) {
                var iframe = $("iframe#" + id);
                $iframe.trigger("iframe-ui-maxsize");
                if ($iframe[0].hasAttribute("frameBorder")) {
                    $iframe.data("frameBorder", $iframe.attr("frameBorder"));
                }
                $iframe.attr("frameBorder", 0);
                $iframe.data("style", $iframe.attr("style"));
                $iframe.addClass("maxsize");
                $iframe.attr("style", "position:fixed; top:0; left:0; width: 100vw;height: 100vh; margin:0; padding:0; z-index: 9999999;");
            }
        }
        UI.restoreIframe = function(id) {
            if (id !== "" && $("iframe#" + id).length > 0) {
                var iframe = $("iframe#" + id);
                var style = $iframe.data("style");
                if (style === null || style === undefined) {
                    style = "";
                }
                $iframe.attr("style", style);
                $iframe.removeAttr("frameBorder");
                if ($iframe.data("frameBorder") !== undefined) {
                    $iframe.attr("frameBorder", $iframe.data("frameBorder"));
                }
                $iframe.removeClass("maxsize");
                $iframe.trigger("iframe-ui-restore");
            }
        }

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