<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page import=" com.ads.agropay.persistence.security.views.User" %>
<%@ page import=" com.ads.rda.bridgeflow.console.ConsoleApplicationCore" %>
<%@ page import=" com.ads.rda.bridgeflow.persistence.artefacts.security.Module" %>
<%@ page import="java.util.List" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%

    // set content type and xml tag
    out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");

    // define variables from incoming columnValuesArray
    String posStart = "";
    if (request.getParameter("posStart") != null) {
        posStart = request.getParameter("posStart");
    } else {
        posStart = "0";
    }

    String count = "";
    if (request.getParameter("count") != null) {
        count = request.getParameter("count");
    } else {
        count = "500";
    }

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    pageContext.setAttribute("currentUser", currentUser);


    try {

        List<Module> modules = ConsoleApplicationCore.getInstance().getModules(true);
        String moduleCode;
        String moduleName;
        String description;
        String icon;
        boolean isActive;
        String status;
        out.write("<rows>");
        for (Module module : modules) {
            moduleCode = module.getModuleCode();
            moduleName = module.getModuleName();
            description = module.getModuleDescription();
            icon = module.getModuleIcon();
            isActive = module.getActive();

            moduleName = (moduleName == null) ? "" : moduleName;
            description = (description == null) ? "" : description;
            icon = (icon == null) ? "" : icon;
            status = isActive ? "Active" : "Inactive";

            out.println("<row id='" + moduleCode + "'>");
            out.println("<cell>");
            out.println("<![CDATA[<b>" + moduleName + "</b>" +
                    "<br/> &nbsp; > " + description +
                    "<br/> &nbsp; > " + icon +
                    "<br/> &nbsp; > Status:" + status + "]]>");
            out.println("</cell>");

            out.println("</row>");
        }

        out.write("</rows>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
