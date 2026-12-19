package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;

public class CustomValidator extends SimpleValidator {

    public CustomValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (!emitCommon) {
            String function = getStringParam("function", null);
            if (function == null) {
                throw new IllegalArgumentException("Expecting 'function' param for custom validator for " + getFieldName());
            }
            if (codeEmitted) {
                out.write("\telse {\n");
            }
            out.write("\t\tif ( !" + function + "( theForm." + getFieldName() + ".value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (codeEmitted) {
                out.write("\t}\n");
            }
        }
        return true;
    }

    public boolean validate(String value) {
        return false;
    }
}