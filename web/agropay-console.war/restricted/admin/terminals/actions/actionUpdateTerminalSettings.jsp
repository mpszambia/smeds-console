<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.UserResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%--
 Created by IntelliJ IDEA.
 User: marcus.achiume
 Date: Oct 2, 2012
 Time: 2:19:41 PM
 To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%
    String output = "-4|Unknown error.";

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    User targetUser = (User) session.getAttribute(User.class.getName());
    try {
        UserResource userResource = ConsoleApplicationCore.getInstance().getUserResource();
        String compositeIdentifier = request.getParameter("moduleCode");
        if (compositeIdentifier != null && compositeIdentifier.contains("_")) {
            String[] values = compositeIdentifier.split("_");
            String moduleCode = values[0];
            Long moduleId = Long.valueOf(values[1]);
            String applicationCode = values[2];
            Long applicationId = Long.valueOf(values[3]);
            Boolean register = Boolean.valueOf(request.getParameter("state"));
            RestResponse<Long> creationResponse = null;
            //register this provider on the scheme
            boolean completed = userResource.updateUserPermission(moduleCode, moduleId, applicationCode, applicationId, targetUser.getUserId(), register, currentUser.getUserId());
            if (completed) {
                output = "0|Success";
            } else {
                //some disaster at the db end
                output = "4|Failed to update permission";
            }
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>