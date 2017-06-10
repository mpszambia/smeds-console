<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.google.gson.Gson" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/json;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 18/07/2016
  Time: 9:09 PM
  To change this template use File | Settings | File Templates.
--%>
<%
    String output = "-4|Unknown error.";

    try {
        Map<String,String> map = null;
        List<Map> jsonData = new ArrayList<Map>();

        Long supplierId = Long.valueOf(request.getParameter("supplierId"));
        List<Input> inputs = ConsoleApplicationCore.getInstance().getInputsResource().getAllInputsBySupplier(supplierId).getPayload().getValues();
        for(Input input : inputs){
            map = new HashMap<String,String>();
            map.put("id", input.getInputId().toString());
            map.put("name", input.getInputName()+" : K"+ CurrencyFormatter.format(input.getUnitPrice(),true));
            jsonData.add(map);
        }

        output = new Gson().toJson(jsonData);
        output= "0|"+output;

    }catch (Exception ex) {
        output = "-4|Internal server error. "+ex.getMessage()+".";
        ex.printStackTrace();
    }
    System.out.println("output = " + output);
    out.print(output);
%>
