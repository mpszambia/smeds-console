<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>


<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.SaccoResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    String saccoGroupLocation = request.getParameter("saccoGroupLocation");
    String saccoGroupName = request.getParameter("saccoGroupName");
    Double shareValue = Double.valueOf(request.getParameter("shareValue"));
    String output = "";
    try{

    SaccoResource saccoResource = ConsoleApplicationCore.getInstance().getSaccoResource();
    RestResponse<Long> restResponse = saccoResource.createGroup(saccoGroupName, Long.valueOf(saccoGroupLocation),shareValue,currentUser.getUserId());

    if (restResponse.isSuccess()) {
        //create a new entry business link entry
        output = "0|Success";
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
