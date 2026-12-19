<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.OrganizationResource" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.TerminalResource" %>
<%@ page import="com.ads.agropay.persistence.views.Organization" %>
<%@ page import="com.ads.agropay.persistence.views.Terminal" %>
<%@ page import="java.util.Objects" %>
<%@ page contentType="text/html" %>

<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>
<%@ taglib prefix="util" uri="mps-util" %>
<util:noCache/>
<%

    String output = "-4|Unknown error.";

    try {
        Terminal terminal = (Terminal) session.getAttribute(Terminal.class.getName());
        long terminalId = terminal.getTerminalId();
        String fieldName = request.getParameter("fieldName");
        String fieldValue = request.getParameter("fieldValue");
        System.out.println("fieldValue = " + fieldValue);
        System.out.println("fieldName = " + fieldName);
        TerminalResource terminalResource = ConsoleApplicationCore.getInstance().getTerminalResource();
        OrganizationResource organizationResource = ConsoleApplicationCore.getInstance().getOrganizationResource();
        String updateValue = "";
        boolean updated = false;
        if(terminal.objectValid()) {
            output = "4|No action taken, field not recognized.";
            if(Objects.equals(fieldName, "terminalStatus")) {
                terminal.setActive(Boolean.parseBoolean(fieldValue));
                terminalResource.update(terminal);
                terminal = terminalResource.getTerminal(terminalId).getPayload();
                updateValue = terminal.isActive()?"Yes":"No";
                updated = true;
            }else if(Objects.equals(fieldName, "synchronize")) {
                boolean synchronize = Boolean.parseBoolean(fieldValue);
                terminal.setSynchronize(synchronize);
                terminalResource.update(terminal);
                terminal = terminalResource.getTerminal(terminalId).getPayload();
                updateValue = String.valueOf(terminal.isSynchronize());
                updated = true;
            }else if(Objects.equals(fieldName, "downloadInterval")) {
                int downloadInterval = Integer.parseInt(fieldValue);
                terminal.setDownloadInterval(downloadInterval);
                terminalResource.update(terminal);
                terminal = terminalResource.getTerminal(terminalId).getPayload();
                updateValue = String.valueOf(terminal.getDownloadInterval());
                updated = true;
            }else if(Objects.equals(fieldName, "terminalCustodian")) {
                Long organizationId = Long.valueOf(fieldValue);
                terminal.setOrganizationId(organizationId);
                Organization organization = organizationResource.getOrganizationById(organizationId).getPayload();
                terminalResource.update(terminal);
                terminal = terminalResource.getTerminal(terminalId).getPayload();
                updateValue = String.valueOf(organization.getOrganizationName());
                updated = true;
            }
            if(updated) {
                output = "0|"+updateValue;
                session.setAttribute(Terminal.class.getName(),terminal);
            }
        }

    } catch (Exception ex) {
        ex.printStackTrace();
        output = "-4|Update failed.";
    }
    System.out.println("output = " + output);
    out.print(output);

%>

