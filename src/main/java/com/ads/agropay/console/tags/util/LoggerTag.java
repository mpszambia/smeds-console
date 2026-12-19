package com.ads.agropay.console.tags.util;

import org.apache.log4j.Logger;
import org.apache.log4j.PropertyConfigurator;

import jakarta.servlet.jsp.JspException;
import jakarta.servlet.jsp.tagext.BodyTagSupport;
import java.lang.reflect.Method;


/**
 * Created by IntelliJ IDEA.
 * User: Marcus Achiume
 * Date: Apr 2, 2004
 * Time: 3:42:41 PM
 * To change this template use File | Settings | File Templates.
 */
public class LoggerTag extends BodyTagSupport {

    private Logger log = null;
    private String configFile = null;
    private String level = null;
    private String context = null;
    private static final String[] LEVELS =
            {"debug", "info", "warn", "error", "fatal"};


    public void setConfigFile(String fileName) {

        this.configFile = fileName;

    }

    public void setLevel(String level) {
        this.level = level;
    }

    public void setContext(String contxt) {
        this.context = contxt;
    }

    public int doEndTag() throws JspException {
        String realPath = pageContext.getServletContext().getRealPath("/" + context);
        String fileSep = System.getProperty("file.separator");

        if (realPath != null && (!realPath.endsWith(fileSep))) {
            realPath = realPath + fileSep;
        }
        //configure the logger if the user provides this optional attribute
        if (configFile == null || configFile.length() < 1) {
            configFile = "log4j.properties";
        }
        PropertyConfigurator.configure(realPath + "WEB-INF/classes" + fileSep + configFile);


        //throw an exceptions if the tag user provides an invalid level,
        //something other than DEBUG, INFO, WARN, ERROR, or FATAL

        level = level.toLowerCase();

        if (!contains(level))
            throw new JspException("The value given for the level attribute is invalid");

        //get the logger defined in the property file
        // com.mps.web.tags.util.LoggerTag
        log = Logger.getLogger(LoggerTag.class);

        String message = getBodyContent().getString().trim();
        Method method = null;
        try {
            method = log.getClass().getMethod(level, new Class[]{Object.class});
            method.invoke(log, new String[]{message});


        } catch (Exception ex) {


        }

        return EVAL_PAGE;
    }//end doendtag

    public void release() {
        //release resources used by instance variables
        log = null;
        configFile = null;
        level = null;

    }//release

    private boolean contains(String str) {

        for (int i = 0; i < LEVELS.length; i++) {
            if (LEVELS[i].equals(str))
                return true;
        }
        return false;
    }//contains

}
