<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.RoleResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.Role" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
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
    RoleResource resource = ConsoleApplicationCore.getInstance().getRoleResource();
    List<Role> activeRoles = resource.getActiveRoles().getPayload().getValues();
    User targetUser = (User) session.getAttribute(User.class.getName());
    Role assignedRole = targetUser.getAssignedRole();

    boolean checked = false;
    try{
        out.println("<items>");
        out.println("<item type=\"label\" label=\"Assign "+targetUser.getDisplayName()+"'s Role\" inputWidth=\"250\" />");
        out.println("<item type=\"block\" inputWidth=\"250\" >");
        /*Start the roles here*/
        for (Role activeRole : activeRoles) {
            checked = false;
            //is this role already assigned to this user?
            if(activeRole.getRoleId()==assignedRole.getRoleId()){
                checked = true;
            }
            out.println("<item type=\"radio\" name=\"role\" value=\""+activeRole.getRoleId()+"\" labelWidth=\"auto\" position=\"label-right\" checked=\""+checked+"\" label=\""+activeRole.getRoleName()+"\" >");
            out.println("</item>");
        }
        out.println("</item>");
        out.write("</items>");
    }catch(Exception ex){
        ex.printStackTrace();
    }
%>
