package com.ads.agropay.console.tags.util;

import jakarta.servlet.jsp.tagext.TagData;
import jakarta.servlet.jsp.tagext.TagExtraInfo;
import jakarta.servlet.jsp.tagext.VariableInfo;

/**
 * Extra info class for the package def tags.
 */
public class VectorTagExtraInfo extends TagExtraInfo {

    /**
     * Gets details of the variables that will be placed
     * directly into the page by the tag.
     *
     * @param data information on the associated tag
     * @return an array of VariableInfo objects
     */
    public VariableInfo[] getVariableInfo(TagData data) {
        return new VariableInfo[]
                {
                        new VariableInfo(
                                data.getId(),
                                "java.util.Vector",
                                true,
                                VariableInfo.AT_END)
                };
    }
}