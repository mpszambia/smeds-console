<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%
    String output = "-4|Unknown error.";
    User user = null;
    try {

        String fname = request.getParameter("fname");
        String lname = request.getParameter("lname");
        RestResponse<String> restResponse = ConsoleApplicationCore.getInstance().getUserResource().generateUserName(fname, lname);
        if (restResponse.isSuccess()) {
            output = "0|" + restResponse.getPayload();
        } else {
            //some disaster at the db end
            output = "4|" + restResponse.getMessage();
        }

    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    }
    out.print(output);

%>

