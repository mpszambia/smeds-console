<%--
  Created by IntelliJ IDEA.
  User: marcus.achiume
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.VirtualStockLevel" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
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
    try{

        VirtualStockLevel virtualStockLevel = null;
        Long locationId = Long.valueOf(request.getParameter("locationId"));
        System.out.println("locationId = " + locationId);
        Long productId = Long.valueOf(request.getParameter("productId"));
        System.out.println("productId = " + productId);
        virtualStockLevel = ConsoleApplicationCore.getInstance().getBusinessResource().getVirtualStockLevelForProductByLocationId(locationId,productId, ProductType.COMMODITY.getType()).getPayload();
        Map map = null;
        List<Map> jsonData = new ArrayList<Map>();
        map = new HashMap<String,String>();
        if(virtualStockLevel.isValid())
        map.put("productName",virtualStockLevel.getProductName());
        map.put("actualQty",virtualStockLevel.getActualQty());
        map.put("incomingQty",virtualStockLevel.getIncomingQty());
        map.put("outgoingQty",virtualStockLevel.getOutgoingQty());
        jsonData.add(map);

        output = new Gson().toJson(jsonData);
        output= "0|"+output;
    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    out.print(output);

%>
