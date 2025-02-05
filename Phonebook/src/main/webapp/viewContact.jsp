<%@page import="java.util.List"%>
<%@page import="com.entity.Contact"%>
<%@page import="com.dao.ContactDAO"%>
<%@page import="com.conn.DbConnect"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
<%@include file="component/allCss.jsp" %>
<style type="text/css">
.crd-ho:hover{
   background-color: #f2f4f5;
}

</style>
	
</head>
<body>
<%@include file="component/navabr.jsp" %>


<% 
if(user == null)
{    session.setAttribute("invalidMsg","Login Please...");
	response.sendRedirect("login.jsp");
}
%>
<% 
String succMsg= (String) session.getAttribute("succMsg");
String failMsg= (String) session.getAttribute("failMsg");
if(succMsg !=null){
%>  
<div class ="alert alert-success" role="alert"><%=succMsg %></div>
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



  
  <div class="container">
  <div class="row p-4">
 
  <%   
  if(user !=null){
  	
	    ContactDAO dao=new ContactDAO(DbConnect.getConn());
	   List<Contact> contact = dao.getAllContact(user.getId());
	     for(Contact c:contact)
	    	 
	     {  
     %>
      <div class="col-md-3"> 
    	  <div class="card crd-ho">
  <div class="card-body">
    <h5>
    Name: 
    <%=c.getName() %></h5>
    
    <p>
    
       Phone no: 
       <%=c.getphno() %></p>
    <p> 
      Email: 
      <%=c.getEmail() %></p>
    <p>
    About:
     <%=c.getAbout() %></p>
   <div class="text-center"> 
   <a  href ="editcontact.jsp?cid=<%=c.getId() %>" class ="btn btn-success btn-sm text-white">Edit</a>
    <a href="delete?cid=<%=c.getId() %>" class= "btn btn-danger btn-sm text-white">Delete</a>

  </div>
  </div>
  
  </div>
    </div>	 
   <% 
     }
    }
  %>
  
       
  
  </div>
  </div>


</body>
</html>