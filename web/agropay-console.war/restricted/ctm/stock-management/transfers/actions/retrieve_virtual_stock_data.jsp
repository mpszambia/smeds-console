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
<%@ page import="com.ads.agropay.persistence.views.VirtualStockLevel" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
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
    List<VirtualStockLevel> levels = new ArrayList<VirtualStockLevel>();
    VirtualStockLevel virtualStockLevel = null;
    List<Map> jsonData = new ArrayList<Map>();
    try{
        Long commodityId = Long.valueOf(request.getParameter("commodityId"));
        User currentUser = (User) session.getAttribute(User.SessionAttributeName);
       List<Location> myLocations = ConsoleApplicationCore.getInstance().getLocationResource().getOrganizationLocations(currentUser.getOrganizationId()).getPayload().getValues();
        for (Location location : myLocations) {
            Long locationId = location.getLocationId();
            virtualStockLevel = ConsoleApplicationCore.getInstance().getBusinessResource().getVirtualStockLevelForProductByLocationId(locationId, commodityId, ProductType.COMMODITY.getType()).getPayload();
            Map map = null;
            map = new HashMap<String, String>();
            if (virtualStockLevel.objectValid()&& virtualStockLevel.getActualQty()>0) {
                map.put("id", virtualStockLevel.getLocationId());
                map.put("name", virtualStockLevel.getLocationName()+" : "+ CurrencyFormatter.format(virtualStockLevel.getActualQty(),false));
                map.put("actualQty",virtualStockLevel.getActualQty());
                map.put("incomingQty",virtualStockLevel.getIncomingQty());
                map.put("outgoingQty",virtualStockLevel.getOutgoingQty());
                jsonData.add(map);
            }
        }
        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>
