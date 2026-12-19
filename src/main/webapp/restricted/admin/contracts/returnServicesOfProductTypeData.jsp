<%@ page import="com.ads.agropay.persistence.views.enums.ProductType" %>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="java.util.*" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="application/json;charset=UTF-8" language="java" %>
<%
  String output = "-4|Unknown error.";

  try {
    ProductType productType = ProductType.resolve(request.getParameter("productType"));
    System.out.println("productType.getType() = " + productType.getType());
    List<ServicesType> organizationTypeServices = new ArrayList<ServicesType>();
    Collections.addAll(organizationTypeServices,ServicesType.values());
    List<ServicesType> required = new ArrayList<ServicesType>();
    for(ServicesType organizationTypeService: organizationTypeServices){
      if(productType.getServices().contains(organizationTypeService)){
          System.out.println("organizationTypeService ==> " + organizationTypeService);
          required.add(organizationTypeService);
      }
    }
    Map<String,String> map = null;
    List<Map> jsonData = new ArrayList<Map>();
    for(ServicesType organizationTypeService: required){
        map = new HashMap<String,String>();
        map.put("id",organizationTypeService.getType());
        map.put("name",organizationTypeService.getReadableValue());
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
