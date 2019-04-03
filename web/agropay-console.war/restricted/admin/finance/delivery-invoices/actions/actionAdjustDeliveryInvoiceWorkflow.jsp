<%@ page import="com.ads.agropay.console.services.ConsoleApplicationCore" %>
<%@ page import="com.ads.agropay.persistence.rest.resources.DeliveryNoteResource" %>
<%@ page import="com.ads.agropay.persistence.security.views.User" %>
<%@ page import="com.ads.agropay.persistence.views.DeliveryNote" %>
<%@ page import="com.ads.agropay.persistence.views.enums.DeliveryNoteStatus" %>
<%@ page contentType="text/html" %>
<%

    DeliveryNoteStatus deliveryNoteStatus = DeliveryNoteStatus.resolve(request.getParameter("action"));
    User currentUser = (User) session.getAttribute(User.SessionAttributeName);
    DeliveryNote deliveryNote = (DeliveryNote) session.getAttribute(DeliveryNote.class.getName());
    DeliveryNoteResource deliveryNoteResource = ConsoleApplicationCore.getInstance().getDeliveryNoteResource();
    String html = "0|";
    try {
        deliveryNote.setDeliveryNoteStatus(deliveryNoteStatus);
        deliveryNoteResource.updateDeliveryNote(deliveryNote);

    } catch (Exception ex) {
        ex.printStackTrace();
        html = "-1|" + ex.getMessage();
    } finally {
        out.write(html);
    }

%>
