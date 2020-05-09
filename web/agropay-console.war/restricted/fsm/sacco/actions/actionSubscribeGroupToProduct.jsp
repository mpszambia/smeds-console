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
<%@ page import="com.ads.agropay.persistence.views.SaccoGroup" %>
<%@ page import="com.ads.agropay.persistence.views.SaccoProductSubscription" %>


<%
    // set content type and xml tag
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");

    User currentUser = (User) session.getAttribute(User.SessionAttributeName);

    SaccoGroup saccoGroup = (SaccoGroup) session.getAttribute(SaccoGroup.class.getName());
    Long productId = Long.valueOf(request.getParameter("productId"));
    Long saccoGroupId = Long.valueOf(request.getParameter("groupId"));
    Boolean status = Boolean.valueOf(request.getParameter("status"));
    String output = "";
    try{
        System.out.println("status ==> " + status);
        RestResponse<Long> restResponse = new RestResponse<>();
        SaccoResource saccoResource = ConsoleApplicationCore.getInstance().getSaccoResource();
        if(status) {
            SaccoProductSubscription saccoProductSubscription = new SaccoProductSubscription(productId, saccoGroupId);
            saccoProductSubscription.setActive(status);
            restResponse = saccoResource.createGroupSubscription(saccoProductSubscription);
        }else{

        }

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
