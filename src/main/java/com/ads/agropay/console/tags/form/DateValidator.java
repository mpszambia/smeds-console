package com.ads.agropay.console.tags.form;

import java.io.IOException;
import java.io.Writer;
import java.text.ParseException;
import java.text.SimpleDateFormat;

public class DateValidator extends SimpleValidator {

    public DateValidator() {
    }

    public boolean emitJavaScript(Writer out, boolean emitCommon)
            throws IOException {
        boolean codeEmitted = super.emitJavaScript(out, emitCommon);
        if (emitCommon) {
            out.write("function validateDate( aValue ) {\n");
            out.write("\tif ( aValue.length == 0 ) return true;\n");
            out.write("\tvar sep = '/';\n");
            out.write("\tif ( aValue.indexOf('-') != -1 ) sep = '-';\n");
            out.write("\tvar parts = aValue.split( sep );\n");
            out.write("\tif ( parts.length != 3 ) return false;\n");
            out.write("\tvar m = parseInt( parts[0],10 );\n");
            out.write("\tvar d = parseInt( parts[1],10 );\n");
            out.write("\tvar y = parseInt( parts[2],10 );\n");
            out.write("\tif ( isNaN(m) || isNaN(d) || isNaN(y) ) return false;\n");
            out.write("\tif ( m < 1 || m > 12 ) return false;\n");
            out.write("\tif ( d < 1 ) return false;\n");
            out.write("\tif ( m == 4 || m == 6 || m == 9 || m == 11 ) {\n");
            out.write("\t\tif ( d > 30 ) return false;\n");
            out.write("\t} else if ( m == 2 ) {\n");
            out.write("\t\tif ( d > 29 ) return false;\n");
            out.write("\t\tvar g=parseInt(y/4,10);\n");
            out.write("\t\tif ( isNaN(g) ) return false;\n");
            out.write("\t\tif ( d == 29 && ((y/4) != g)) return false;\n");
            out.write("\t} else {\n");
            out.write("\t\tif ( d > 31 ) return false;\n");
            out.write("\t}\n");
            out.write("\treturn true;\n");
            out.write("}\n");
        } else {
            if (codeEmitted) {
                out.write("\telse {\n");
            }
            out.write("\t\tif ( !validateDate( theForm.elements['" + getFieldName() + "'].value ) ) {\n");
            emitJavaScriptFailCode(out);
            out.write("\t\t}\n");
            if (codeEmitted) {
                out.write("\t}\n");
            }
        }
        return true;
    }

    public boolean validate(String aValue) {
        if (!super.validate(aValue)) {
            return false;
        }
        if (aValue == null) {
            return true;
        }
        char sep = aValue.indexOf('-') != -1 ? '-' : '/';
        String mask = "M" + sep + "d" + sep + "y";
        SimpleDateFormat formatter = new SimpleDateFormat(mask);
        try {
            java.util.Date dt = formatter.parse(aValue);
            int n = aValue.indexOf(sep);
            if (n == -1) {
                return false;
            }
            int m1 = Integer.parseInt(aValue.substring(0, n));
            formatter.applyPattern("M");
            int m2 = Integer.parseInt(formatter.format(dt));
            return m1 == m2;
        } catch (ParseException _ex) {
            return false;
        }
    }
}