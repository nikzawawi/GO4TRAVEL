package com.go4travel.handler;

import com.go4travel.domain.TravelPackage;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

/** Tells TravelPackage the context path, so an uploaded package photo gets a correct link (/ISP551/files/pkg_...). */
@WebListener
public class AppContextListener implements ServletContextListener {
    @Override public void contextInitialized(ServletContextEvent e) { TravelPackage.setContextPath(e.getServletContext().getContextPath()); }
    @Override public void contextDestroyed(ServletContextEvent e) { }
}
