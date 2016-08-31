<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Commodity" %>
<%@ page import="com.ads.agropay.persistence.views.Service" %>
<%@ page import="javax.json.Json" %>
<%@ page import="javax.json.stream.JsonGenerator" %>
<%@ page import="javax.json.stream.JsonGeneratorFactory" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page autoFlush="true" %>
<%--
  Created by IntelliJ IDEA.
  User: marcus
  Date: 07/06/2016
  Time: 11:31 PM
  To change this template use File | Settings | File Templates.
--%>

<%
    response.addHeader("Expires","-1");
    response.addHeader("Pragma","no-cache");
    response.setContentType("text/json");
    try {
        Long serviceId = Long.valueOf(request.getParameter("serviceId"));
        Service service =  ConsoleApplicationCore.getInstance().getAgroServicesResource().getById(serviceId).getPayload();
        List<Commodity> commodities =  ConsoleApplicationCore.getInstance().getAgroServicesResource().getServiceCommodities(serviceId).getPayload().getValues();
        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", service.getServiceName())
                .writeStartArray("children")
               /*Add the holding depots*/
                .writeStartObject()
                .write("name","Associated Commodities")
                .writeStartArray("children");

        for (Commodity commodity : commodities) {
                generator.writeStartObject()
                        .write("name", commodity.getCommodityName())
                        .write("size", 3534)
                        .writeEnd();//close this holding depot
        }
        generator.writeEnd()//close holding depot children array
                .writeEnd();//close holding depot
            /*End the holding depot*/
            /*End the regional offices*/
        generator.writeEnd()//close the children array
                .writeEnd();//close the input object
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
