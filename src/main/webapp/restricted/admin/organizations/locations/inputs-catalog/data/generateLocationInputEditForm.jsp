<%--
  Created by IntelliJ IDEA.
  User: david.mulenga
  Date: Jul 20, 2010
  Time: 1:01:41 PM
  To change this template use File | Settings | File Templates.
--%>

<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.LocationInput" %>
<%@ page import="com.mps.util.CurrencyFormatter" %>
<%@ taglib prefix="util" uri="mps-util" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%

    // set content type and xml tag
    response.setContentType("text/xml");
    response.addHeader("Expires","-1");
    response.addHeader("Pragma", "no-cache");
    // define variables from incoming values
    LocationInput locationInput = (LocationInput) session.getAttribute(LocationInput.class.getName());
    Input input = locationInput.getInput();
    try{
        out.println("<items>");
        out.println("<item type=\"settings\"   position=\"label-left\" labelWidth=\"auto\" />");
        out.println("<item type=\"label\" label=\"Product: "+input.getInputName()+"\"/>");
        out.println("<item type=\"input\" inputWidth=\"60\"  name=\"price\"  label=\"Location Price: K\"  value=\""+CurrencyFormatter.format(locationInput.getLocationPrice(),true)+"\"  />");
        out.write("</items>");
    }catch(Exception ex){
        ex.printStackTrace();
    }
%>
