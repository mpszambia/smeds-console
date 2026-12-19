<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="jakarta.json.Json" %>
<%@ page import="jakarta.json.stream.JsonGenerator" %>
<%@ page import="jakarta.json.stream.JsonGeneratorFactory" %>
<%@ page import="java.util.ArrayList" %>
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
        Long agroDealerId = Long.valueOf(request.getParameter("agroDealerId"));
        AgroDealer agroDealer = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerById(agroDealerId).getPayload();
        List<Organization> organizations = new ArrayList<Organization>();
        RestResponse<DataTransferList<Organization>> restResponse = ConsoleApplicationCore.getInstance().getAgroDealerResource().getAgroDealerPartners(agroDealerId);
        if (restResponse.isSuccess()) {
            DataTransferList<Organization> dtl = restResponse.getPayload();
            organizations = dtl.getValues();
        }

        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", agroDealer.getOrganizationCode())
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
                .write("name", OrganizationType.COMMODITY_TRADER.getName()+"s")
                .writeStartArray("children");
        for (Organization organization : organizations) {
            if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == OrganizationType.COMMODITY_TRADER) {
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
        System.out.println("agroDealerId = " + agroDealerId);
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
