package com.server;

import java.io.File;

import org.apache.catalina.WebResourceRoot;
import org.apache.catalina.core.StandardContext;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;

public class TomcatLauncher {

	public static void main(String[] args) throws Exception {
		String portProp = System.getProperty("port", System.getenv("PORT"));
		int port = (portProp != null && !portProp.trim().isEmpty()) ? Integer.parseInt(portProp.trim()) : 8080;

		String contextPath = System.getProperty("contextPath", "/");
		if (!contextPath.isEmpty() && !contextPath.startsWith("/")) {
			contextPath = "/" + contextPath;
		}
		if ("/".equals(contextPath)) {
			contextPath = "";
		}

		String basePath = System.getProperty("app.basedir");
		File projectDir = (basePath != null && !basePath.trim().isEmpty())
				? new File(basePath.trim())
				: new File(".");
		if (!new File(projectDir, "src/main/webapp").exists()
				&& new File("Phone-book-Management-System/Phonebook/src/main/webapp").exists()) {
			projectDir = new File("Phone-book-Management-System/Phonebook");
		}

		File webappDir = new File(projectDir, "src/main/webapp");
		File classesDir = new File(projectDir, "target/classes");
		String tomcatBaseProp = System.getProperty("tomcat.basedir");
		File baseDir = (tomcatBaseProp != null && !tomcatBaseProp.trim().isEmpty())
				? new File(tomcatBaseProp.trim())
				: new File(projectDir, "target/tomcat");
		if (!baseDir.exists()) {
			baseDir.mkdirs();
		}

		Tomcat tomcat = new Tomcat();
		tomcat.setBaseDir(baseDir.getAbsolutePath());
		tomcat.setPort(port);
		tomcat.getConnector();

		StandardContext ctx = (StandardContext) tomcat.addWebapp(contextPath, webappDir.getAbsolutePath());
		ctx.setParentClassLoader(TomcatLauncher.class.getClassLoader());
		WebResourceRoot resources = new StandardRoot(ctx);
		resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/classes", classesDir.getAbsolutePath(), "/"));
		ctx.setResources(resources);

		tomcat.start();
		System.out.println("Phonebook Management System started at http://localhost:" + port + (contextPath.isEmpty() ? "/" : contextPath + "/"));
		tomcat.getServer().await();
	}
}
