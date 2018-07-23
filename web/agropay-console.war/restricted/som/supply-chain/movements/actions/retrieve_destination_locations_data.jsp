<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>


<%

    // set content type and xml tag
    response.addHeader("Expires", "-1");
    response.addHeader("Pragma", "no-cache");
    response.setContentType("text/xml");
    String output = "-4|Unknown error.";
    Long supplyContractId = Long.valueOf(request.getParameter("supplyContractId"));
    long organizationId = 0;
    try {
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        if (supplyContractId < 1) {
            User currentUser = (User) session.getAttribute(User.SessionAttributeName);
            organizationId = currentUser.getOrganizationId();
        } else {
            Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(supplyContractId).getPayload();
            organizationId = contract.getContractorId();
        }
        List<Location> locations = ConsoleApplicationCore.getInstance().getLocationResource().getOrganizationLocations(organizationId).getPayload().getValues();
        for (Location location : locations) {

            map = new HashMap<String, String>();
            map.put("id", location.getLocationId());
            map.put("name", location.getLocationName());
            jsonData.add(map);
        }

        output = new Gson().toJson(jsonData);
        output = "0|" + output;
    } catch (Exception ex) {
        output = "-4|Internal server error. " + ex.getMessage() + ".";
        ex.printStackTrace();
    } finally {
        out.print(output);
    }


%>
