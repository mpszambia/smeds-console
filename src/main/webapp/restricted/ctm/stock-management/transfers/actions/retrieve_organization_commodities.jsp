<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>


<%
    // set content type and xml tag
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/xml");
    String output = "-4|Unknown error.";
    List<Map<String,String>> jsonData = new ArrayList<Map<String,String>>();
    Map<String,String> map = null;
    try{
        long organizationId = Long.valueOf(request.getParameter("organizationId"));
        List<Commodity> commodities = ConsoleApplicationCore.getInstance().getCommoditiesResource().getAllCommoditiesByTrader(organizationId).getPayload().getValues();
        for (Commodity commodity : commodities) {
            map = new HashMap<String, String>();
            map.put("id", String.valueOf(commodity.getCommodityId()));
            map.put("name", commodity.getCommodityName());
            jsonData.add(map);
        }
        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>
