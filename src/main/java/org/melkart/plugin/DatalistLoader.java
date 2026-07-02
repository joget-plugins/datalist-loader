package org.melkart.plugin;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.util.HashMap;
import java.util.Map;

import org.joget.apps.app.service.AppUtil;
import org.joget.apps.form.model.Element;
import org.joget.apps.form.model.FormBuilderPalette;
import org.joget.apps.form.model.FormBuilderPaletteElement;
import org.joget.apps.form.model.FormContainer;
import org.joget.apps.form.model.FormData;
import org.joget.apps.form.service.FormUtil;
import org.joget.commons.util.LogUtil;

public class DatalistLoader extends Element implements FormBuilderPaletteElement, FormContainer {
   
    public static String MESSAGES_PATH = "messages/DatalistLoader";

	@Override
	public String getClassName() {
		return getClass().getName();
	}

	@Override
	public String getLabel() {
		return "Datalist Loader";
	}

	@Override
	public String getPropertyOptions() {
        return AppUtil.readPluginResource(getClassName(), "/properties/DatalistLoader.json", null, true, MESSAGES_PATH);
	}

	@Override
	public String getDescription() {
		return "Load Datalist inside a Form";
	}

	@Override
	public String getName() {
		return "Datalist Loader";
	}

	@Override
	public String getVersion() {
		return "1.4.3";
	}

	@Override
	public Boolean selfValidate(FormData formData) {
		return true;
	}

	@Override
	public FormData formatDataForValidation(FormData formData) {
		return formData;
	}

	@Override
	public String renderTemplate(FormData formData, Map dataModel) {
		String template = "DatalistLoad.ftl";

		String readonly = this.getPropertyString("readonly");

        // set value
        String value = FormUtil.getElementPropertyValue(this, formData);
        dataModel.put("value", value);
        
        String iframeSrc = getPropertyString("datalistUrl");
		log("iframeSrc", iframeSrc);
		if (iframeSrc != null && !iframeSrc.isEmpty()) {
			String paramOperator = iframeSrc.contains("?") == true ? "&" : "?";
			iframeSrc += paramOperator + "embed=true";
			Object[] parameters = (Object[]) getProperty("parameters");
			if (parameters != null) {
				for (Object o : parameters) {
					Map param = (HashMap) o;
					String paramName = (String) param.get("paramName");
					String paramValue = (String) param.get("paramValue");
					String paramSecondValue = (String) param.get("paramSecondValue");
					if (paramName != null && !paramName.isEmpty()) {
						String paramValueToUse = getParamValue(paramValue, paramSecondValue);
						log("param", paramName+"="+paramValueToUse);
						paramOperator = iframeSrc.contains("?") == true ? "&" : "?";
						iframeSrc += paramOperator + encode(paramName) + "=" + encode(paramValueToUse);
					}
				}
			}

			paramOperator = iframeSrc.contains("?") == true ? "&" : "?";
			iframeSrc += readonly.equals("true") ? (paramOperator + "datalist_readonly=true") : "";

			log("iframeSrc with params", iframeSrc);

			dataModel.put("iframeSrc", iframeSrc);
			dataModel.put("blurOverlay", getPropertyString("blurOverlay"));
		}

        String html = FormUtil.generateElementHtml(this, formData, template, dataModel);
        return html;
	}

	private String encode(String value) {
		if (value == null) {
			return "";
		}
		try {
			return URLEncoder.encode(value, "UTF-8");
		} catch (UnsupportedEncodingException e) {
			// UTF-8 is always available; fall back to the raw value defensively.
			return value;
		}
	}

	private String getParamValue(String paramValue, String paramSecondValue) {
		String value = "";
		if (paramValue != null && !paramValue.isEmpty()) {
			String[] parts = paramValue.split("\\|");
			for (String part: parts) {
				if (!part.startsWith("#") || !part.endsWith("#")) {
					value = part;
					break;
				}
			}
		}
		if (value.isEmpty() && paramSecondValue != null && !paramSecondValue.isEmpty()) {
			value = paramSecondValue;
			String[] parts = paramSecondValue.split("\\|");
			for (String part: parts) {
				if (!part.startsWith("#") || !part.endsWith("#")) {
					value = part;
					break;
				}
			}
		}
		return value == null || value.isEmpty() ? "NotFound" : value;
	}

	@Override
	public String getFormBuilderTemplate() {
        return "<div style='border: 2px dashed black;padding: 20px;text-align: center;border-radius: 10px;'><i class=\"fas fa-list-alt\"></i> Datalist Loader</div>";
	}

	@Override
	public String getFormBuilderCategory() {
		return FormBuilderPalette.CATEGORY_CUSTOM;
	}

	@Override
	public String getFormBuilderIcon() {
		return "<i class=\"fas fa-list-alt\"></i>";
	}

	@Override
	public int getFormBuilderPosition() {
		return 100;
	}

    private void log(String info, String message) {
        String debug = this.getPropertyString("debug");
        if (debug.equals("true")) {
            LogUtil.warn(info, message);
            LogUtil.info("---------------", "-------------------------");
        }
    }

}
