<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.security.views.Location" %>
<%@ page import="com.ads.agropay.persistence.views.Input" %>
<%@ page import="com.ads.agropay.persistence.views.enums.LocationType" %>
<%@ page import="jakarta.json.Json" %>
<%@ page import="jakarta.json.stream.JsonGenerator" %>
<%@ page import="jakarta.json.stream.JsonGeneratorFactory" %>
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
        Long productId = Long.valueOf(request.getParameter("productId"));
        Input input =  ConsoleApplicationCore.getInstance().getInputsResource().getById(productId).getPayload();
        List<Location> inputLocations = ConsoleApplicationCore.getInstance().getInputsResource().getInputLocationsByInputId(productId).getPayload().getValues();
        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", input.getInputName())
                .writeStartArray("children")
               /*Add the holding depots*/
                .writeStartObject()
                .write("name", LocationType.REGIONAL_OFFICE.getName()+"s")
                .writeStartArray("children");

        for (Location location : inputLocations) {
            if (com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType()) == LocationType.REGIONAL_OFFICE) {
                generator.writeStartObject()
                        .write("name", location.getLocationName())
                        .write("size", 3534)
                        .writeEnd();//close this holding depot
            }
        }
        generator.writeEnd()//close holding depot children array
                .writeEnd();//close holding depot
            /*End the holding depot*/
            /*Add the retail outlets*/
        generator.writeStartObject()
                .write("name", LocationType.HOLDING_DEPOT.getName()+"s")
                .writeStartArray("children");
        for (Location location : inputLocations) {
            if (com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType()) == LocationType.HOLDING_DEPOT) {
                generator.writeStartObject()
                        .write("name", location.getLocationName())
                        .write("size", 3534)
                        .writeEnd();//close this retail outlet
            }
        }
        generator.writeEnd()//close the retail outlet array
                .writeEnd();//close the retail outlet object
            /*End the retail outlets*/
            /*Add the regional offices*/
        generator.writeStartObject()
                .write("name",LocationType.RETAIL_OUTLET.getName()+"s")
                .writeStartArray("children");
        for (Location location : inputLocations) {
            if (com.ads.agropay.persistence.views.enums.LocationType.resolve(location.getLocationType()) == LocationType.RETAIL_OUTLET) {
                generator.writeStartObject()
                        .write("name", location.getLocationName())
                        .write("size", 3534)
                        .writeEnd(); //close this regional offices
            }
        }
        generator.writeEnd()//close the regional offices array
                .writeEnd();//close the regional offices object
            /*End the regional offices*/
        generator.writeEnd()//close the children array
                .writeEnd();//close the input object
        System.out.println("agroDealerId = " + productId);
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
