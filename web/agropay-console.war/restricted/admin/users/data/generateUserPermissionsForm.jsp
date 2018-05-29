<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.security.views.ModuleApplication" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires","-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    List<Module> modules = (List<Module>) session.getAttribute("modules");
    try{
        out.println("<items>");
        /*Start the modules here*/
        List<ModuleApplication> applications = null;
        for (Module module : modules) {
            out.println("<item type=\"block\" inputWidth=\"250\" >");
            out.println("<item type=\"checkbox\" name=\""+module.getCode()+"\" labelWidth=\"auto\" position=\"label-right\" checked=\"false\" label=\""+module.getName()+"\" >");
            applications = module.getModuleApplications();
            for (ModuleApplication moduleApplication : applications) {
                out.println("<item type=\"checkbox\" checked=\"false\" name=\""+moduleApplication.getCode()+"\" position=\"label-right\" labelWidth=\"auto\" label=\"" + moduleApplication.getName() + "\"/>");
            }
            out.println("</item>");
            out.println("</item>");
            /*New column*/
            out.println("<item type=\"newcolumn\" />");
        }
        out.write("</items>");
    }catch(Exception ex){
        ex.printStackTrace();
    }
%>
