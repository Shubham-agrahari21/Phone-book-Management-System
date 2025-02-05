<%@page import="com.entity.Contact"%>
<%@page import="com.conn.DbConnect"%>
<%@page import="com.dao.ContactDAO"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<%@include file="component/allCss.jsp" %>
</head>
<body>
<%@include file="component/navabr.jsp" %>
<% 
if(user == null)
{   
	session.setAttribute("invalidMsg","Login Please...");
	response.sendRedirect("login.jsp");
}
%>
       <div class="conatiner-fluid">
<div class ="row p-2">
<div class="col-md-4 offset-md-4">
<div class="card">
<div class ="card-body">
<h4 class="text-center text-success">Edit Contact Page</h4>

<% String succMsg= (String) session.getAttribute("succMsg");
   String failMsg= (String) session.getAttribute("failMsg");

   if(succMsg !=null)
   { 
   %>
      <p class="text-success text-center" ><%=succMsg %></p>
   <% 
    session.removeAttribute("succMsg");
   }
   if(failMsg!=null)
   { 
   %>
      <p class="text-danger text-center" ><%=failMsg %></p>
       
   <%
   session.removeAttribute("failMsg");
   }
   %>
 <form action="update" method="post">
    <% 
         int cid = Integer.parseInt(request.getParameter("cid"));
      ContactDAO dao=new ContactDAO(DbConnect.getConn());
   Contact c= dao.getContactByID(cid);
    
    %>
      <div class="form-group"> 
    <label for="exampleInputEmail1">Enter Name</label>
    <input value ="<%=c.getName() %>" name="name" type="text" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp" placeholder="Enter Name">
   
  </div>
 
  <div class="form-group">
    <label for="exampleInputEmail1">Email address</label>
    <input  value ="<%=c.getEmail() %>"  name="email" type="email" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp" placeholder="Enter email">
   
  </div>
  <div class="form-group">
    <label for="exampleInputEmail1">Enter Phone No:</label>
    <input value ="<%=c.getphno() %>" name="phno" type="number" class="form-control" id="exampleInputEmail1" aria-describedby="emailHelp">
   
  </div>
  <div class="form-group">
    <textarea row="3" cols="" placeholder="Enter About"  name="about" class="form-control"> <%=c.getAbout() %></textarea>
   
  </div>

    <div class="text-center mt-2"> 
     <button type="submit" class="btn btn-primary">Save Contact</button>
     </div>
 
</form>
   </div>
     </div>
         </div>
           </div>
                </div>
 <%@include file ="component/footer.jsp" %> 
     </body>
</html>
 