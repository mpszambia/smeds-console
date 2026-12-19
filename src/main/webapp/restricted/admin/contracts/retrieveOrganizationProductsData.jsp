<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.AgroServicesResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.CommoditiesResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.InputsResource" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity"%>
<%@ page import="com.ads.agropay.persistence.views.Input"%>
<%@ page import="com.ads.agropay.persistence.views.Service"%>
<%@ page import="com.ads.agropay.persistence.views.enums.ProductType"%>
<%@ page import="com.ads.agropay.persistence.views.enums.ServicesType"%>
<%@ page import="com.google.gson.Gson"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>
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
    Map<String,String> map = null;
    List<Map> jsonData = new ArrayList<Map>();

     Long organizationId = Long.valueOf(request.getParameter("organizationId"));
     ProductType productType = ProductType.resolve(request.getParameter("productType"));
     ServicesType servicesType = ServicesType.resolve(request.getParameter("contractType"));
     if(productType==ProductType.COMMODITY){
      //check commodity catalog
    CommoditiesResource commoditiesResource =  ConsoleApplicationCore.getInstance().getCommoditiesResource();
    List<Commodity> commodities = commoditiesResource.getAllCommoditiesByTrader(organizationId).getPayload().getValues();
     for(Commodity commodity: commodities){
        map = new HashMap<String,String>();
        map.put("id",commodity.getCommodityId().toString());
        map.put("name",commodity.getCommodityName());
        jsonData.add(map);
      }
     }else if(productType==ProductType.INPUT){
       //check input catalog
       InputsResource inputsResource = ConsoleApplicationCore.getInstance().getInputsResource();
       List<Input> inputs = inputsResource.getAllInputsBySupplier(organizationId).getPayload().getValues();
        for(Input input: inputs){
        map = new HashMap<String,String>();
        map.put("id",input.getInputId().toString());
        map.put("name",input.getInputName());
        jsonData.add(map);
      }
     }else if(productType==ProductType.SERVICE || productType==ProductType.FINANCIAL_PRODUCT){
       //check service catalog
        AgroServicesResource agroServicesResource = ConsoleApplicationCore.getInstance().getAgroServicesResource();
       List<Service> agroServices = agroServicesResource.getAllAgroServicesByProvider(organizationId).getPayload().getValues();
        for(Service agroService: agroServices){
        if(agroService.getServicesType()==servicesType){
        map = new HashMap<String,String>();
        map.put("id",agroService.getAgroServiceId().toString());
        map.put("name",agroService.getServiceName());
        jsonData.add(map);
        }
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
