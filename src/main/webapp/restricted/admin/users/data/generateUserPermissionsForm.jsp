<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.security.views.Module" %>
<%@ page import="com.ads.agropay.persistence.security.views.ModuleApplication" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.security.views.UserPermission" %>
<%@ page import="java.util.List" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    List<Module> modules = (List<Module>) session.getAttribute("modules");
    User targetUser = (User) session.getAttribute(User.class.getName());
    List<UserPermission> permissions = targetUser.getUserPermissions();
    boolean checked = false;
    try {
        out.println("<items>");
        /*Start the modules here*/
        List<ModuleApplication> applications = null;
        for (Module module : modules) {
            if (module.isActive()) {
                checked = false;
                for (UserPermission permission : permissions) {
                    //is this module in the permissions already
                    if (permission.getModuleId() == module.getModuleId()) {
                        checked = true;
                        break;
                    }
                }
                out.println("<item type=\"block\" inputWidth=\"250\" >");
                out.println("<item type=\"checkbox\" name=\"" + module.getCode() + "\" labelWidth=\"auto\" position=\"label-right\" checked=\"" + checked + "\" label=\"" + module.getName() + "\" >");
                applications = module.getModuleApplications();
                int rows = 0;
                for (ModuleApplication moduleApplication : applications) {
                    if (moduleApplication.isActive()) {
                        checked = false;
                        for (UserPermission permission : permissions) {
                            //is this module is in the permissions already
                            if (permission.getApplicationId() == moduleApplication.getApplicationId()) {
                                checked = true;
                                break;
                            }
                        }
                        out.println("<item type=\"checkbox\" checked=\"" + checked + "\" name=\"" + module.getCode() + "_" + module.getModuleId() + "_" + moduleApplication.getCode() + "_" + moduleApplication.getApplicationId() + "\" position=\"label-right\" labelWidth=\"auto\" label=\"" + moduleApplication.getName() + "\"/>");
                        rows++;
                        if (rows > 8) {
                            /*New column*/
                            out.println("<item type=\"newcolumn\" />");
                            rows = 0;
                        }
                    }
                }
            }
            out.println("</item>");
            out.println("</item>");
            /*New column*/
            out.println("<item type=\"newcolumn\" />");
        }
        out.write("</items>");
    } catch (Exception ex) {
        ex.printStackTrace();
    }
%>
