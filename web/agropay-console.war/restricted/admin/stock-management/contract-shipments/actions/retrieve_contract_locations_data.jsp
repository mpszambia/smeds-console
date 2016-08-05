<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Contract" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    String output = "-4|Unknown error.";
    Long contractId = Long.valueOf(request.getParameter("contractId"));
    String type = request.getParameter("type");
    Long organizationId = null;
    try{
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        Contract contract = ConsoleApplicationCore.getInstance().getContractResource().getById(contractId).getPayload();
        if(Objects.equals(type, "source")){
            organizationId = contract.getContractorId();
        }else if(Objects.equals(type, "destination")){
            organizationId = contract.getClientId();
        }

        List<Location> locations = ConsoleApplicationCore.getInstance().getLocationResource().getOrganizationLocations(organizationId).getPayload().getValues();
        for (Location location : locations) {

            map = new HashMap<String,String>();
            map.put("id",location.getLocationId());
            map.put("name",location.getLocationName());
            jsonData.add(map);
        }

        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    } finally {
        out.print(output);
    }


%>
