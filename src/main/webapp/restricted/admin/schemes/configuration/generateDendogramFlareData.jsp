<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Scheme" %>
<%@ page import="com.ads.agropay.persistence.views.enums.OrganizationType" %>
<%@ page import="jakarta.json.Json" %>
<%@ page import="jakarta.json.stream.JsonGenerator" %>
<%@ page import="jakarta.json.stream.JsonGeneratorFactory" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.HashSet" %>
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
        Long schemeId = Long.valueOf(request.getParameter("terminalId"));
        Scheme scheme = ConsoleApplicationCore.getInstance().getSchemeResource().getById(schemeId).getPayload();
        final Set<Organization> organizations = scheme.getSchemeParticipants();
        Set<OrganizationType> registeredTypes = new HashSet<OrganizationType>();
        for (Organization organization : organizations) {
            registeredTypes.add(organization.getOrganizationType());
        }
        //now remove what we do not expect in a scheme

        Map<String, Object> properties = new HashMap<String, Object>(1);
        properties.put(JsonGenerator.PRETTY_PRINTING, true);
        JsonGeneratorFactory factory = Json.createGeneratorFactory(properties);
        JsonGenerator generator = factory.createGenerator(out);
        generator.writeStartObject()
                .write("name", scheme.getSchemeName())
                .writeStartArray("children");
        /*begin adding the organization types here*/
        for (OrganizationType organizationType : registeredTypes) {
            //open the type object
            generator.writeStartObject()
                    .write("name", organizationType.getName()+"s")
                    .writeStartArray("children");
            //now add its children
            for (Organization organization : organizations) {
                if (com.ads.agropay.persistence.views.enums.OrganizationType.resolve(organization.getOrganizationType()) == organizationType) {
                    generator.writeStartObject()
                            .write("name", organization.getOrganizationName())
                            .write("size", 3534)
                            .writeEnd();//close this organization
                }
            }
            generator.writeEnd()//close the children array
                    .writeEnd();//close the type object
            /*End the type*/
        }
        generator.writeEnd()//close the children array
                .writeEnd();//close the scheme object
        generator.close();

    }catch(Throwable throwable){
        throwable.printStackTrace();
    }
%>
