package com.ads.agropay.console.tags.util;

import jakarta.servlet.jsp.tagext.TagData;
import jakarta.servlet.jsp.tagext.TagExtraInfo;
import jakarta.servlet.jsp.tagext.VariableInfo;

public class StringVariable extends TagExtraInfo {

    public StringVariable() {
    }

    public VariableInfo[] getVariableInfo(TagData tagdata) {
        String s = tagdata.getAttributeString("id");
        if (s == null) {
            return null;
        } else {
            VariableInfo variableinfo = new VariableInfo(s, "java.lang.String", true, VariableInfo.AT_END);
            VariableInfo avariableinfo[] = {
                    variableinfo
            };
            return avariableinfo;
        }
    }
}