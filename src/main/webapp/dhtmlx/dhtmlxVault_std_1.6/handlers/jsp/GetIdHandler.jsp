<%
    String id = request.getSession().getId().toString();
    out.println(id);
    session.setAttribute("FileUpload.Progress." + id, "0");
%>