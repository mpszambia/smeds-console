<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="jakarta.json.Json" %>
<%@ page import="jakarta.json.stream.JsonGenerator" %>
<%@ page import="jakarta.json.stream.JsonGeneratorFactory" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Set" %>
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
        Scheme scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(productId).getPayload();
        Set<Organization> organizations = scheme.getSchemeParticipants();
        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", scheme.getSchemeName())
                .writeStartArray("children")
               /*Add the banks*/
                .writeStartObject()
                .write("name", OrganizationType.BANK.getName()+"s")
                .writeStartArray("children");

        for (Organization organization : organizations) {
            if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.BANK) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationCode())
                        .write("size", 3534)
                        .writeEnd();//close this bank
            }
        }
        generator.writeEnd()//close banks children array
                .writeEnd();//close banks
            /*End the banks*/
            /*Add the input suppliers*/
        generator.writeStartObject()
                .write("name", OrganizationType.AIS.getName()+"s")
                .writeStartArray("children");
        for (Organization organization : organizations) {
            if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.AIS) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationCode())
                        .write("size", 3534)
                        .writeEnd();//close this AIS
            }
        }
        generator.writeEnd()//close the AIS array
                .writeEnd();//close the AIS object
            /*End the input suppliers*/
            /*Add the Commodity Traders*/
        generator.writeStartObject()
                .write("name", OrganizationType.AGRO_DEALER.getName()+"s")
                .writeStartArray("children");
        for (Organization organization : organizations) {
            if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.AGRO_DEALER) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationCode())
                        .write("size", 3534)
                        .writeEnd(); //close this CT
            }
        }
        generator.writeEnd()//close the CT array
                .writeEnd();//close the CT object
            /*End the Commodity Traders*/
        generator.writeEnd()//close the children array
                .writeEnd();//close the SME retailer object
        System.out.println("agroDealerId = " + productId);
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
