<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.AgroDealer" %>
<%@ page import="com.ads.agropay.persistence.views.DataTransferList" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.RestResponse" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="javax.json.Json" %>
<%@ page import="javax.json.stream.JsonGenerator" %>
<%@ page import="javax.json.stream.JsonGeneratorFactory" %>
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
        boolean hasChildren = false;
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", agroDealer.getOrganizationCode())
                .writeStartArray("children")
               /*Add the banks*/
                .writeStartObject()
                .write("name", "Banks")
                .writeStartArray("children");

        for (Organization organization : organizations) {
            if (organization.getOrganizationType() == OrganizationType.BANK) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationName())
                        .write("size", 3534)
                        .writeEnd();//close this bank
                hasChildren = true;
            }
        }
        generator.writeEnd()//close banks children array
                .writeEnd();//close banks
       /* if (hasChildren) {
            generator.writeEnd();//close banks
        }*/
            /*End the banks*/
            /*Add the input suppliers*/
        generator.writeStartObject()
                .write("name", "Input Suppliers")
                .writeStartArray("children");
        hasChildren = false;
        for (Organization organization : organizations) {
            if (organization.getOrganizationType() == OrganizationType.AIS) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationName())
                        .write("size", 3534)
                        .writeEnd();//close this AIS
                hasChildren = true;
            }
        }
        generator.writeEnd()//close the AIS array
                .writeEnd();//close the AIS object
       /* if (hasChildren) {
            generator.writeEnd();
        }*/
        hasChildren = false;
            /*End the input suppliers*/
            /*Add the Commodity Traders*/
        generator.writeStartObject()
                .write("name", "Commodity Traders")
                .writeStartArray("children");
        for (Organization organization : organizations) {
            if (organization.getOrganizationType() == OrganizationType.CT) {
                generator.writeStartObject()
                        .write("name", organization.getOrganizationName())
                        .write("size", 3534)
                        .writeEnd(); //close this CT
                hasChildren = true;
            }
        }
        generator.writeEnd()//close the CT array
                .writeEnd();//close the CT object
      /*  if (hasChildren) {
            generator.writeEnd();
        }*/
            /*End the Commodity Traders*/
        generator.writeEnd()//close the children array
                .writeEnd();//close the agro-dealer object
        System.out.println("agroDealerId = " + agroDealerId);
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
