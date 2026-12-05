package com.gameverse.spring;

import org.junit.jupiter.api.Test;
import org.springframework.context.support.StaticApplicationContext;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.servlet.mvc.method.annotation.RequestMappingHandlerMapping;

import static org.junit.jupiter.api.Assertions.assertDoesNotThrow;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class AdminCategoriaMappingTest {

    @Test
    void apiPublicaYControladoresAdminNoColisionanAlIniciarSpringMvc() {
        StaticApplicationContext context = new StaticApplicationContext();
        context.getDefaultListableBeanFactory().registerSingleton(
                "categoriaSpringController",
                new CategoriaSpringController(null)
        );
        context.getDefaultListableBeanFactory().registerSingleton(
                "adminCategoriaController",
                new AdminCategoriaController(null)
        );
        context.getDefaultListableBeanFactory().registerSingleton(
                "adminUsuarioController",
                new AdminUsuarioController(null)
        );
        context.getDefaultListableBeanFactory().registerSingleton(
                "adminController",
                new AdminController(null, null, null, null)
        );
        context.refresh();

        try {
            RequestMappingHandlerMapping mappings = new RequestMappingHandlerMapping();
            mappings.setApplicationContext(context);
            assertDoesNotThrow(mappings::afterPropertiesSet);
            assertTrue(mappings.getHandlerMethods().entrySet().stream().anyMatch(entry ->
                    entry.getValue().getBeanType() == AdminController.class
                            && entry.getKey().getPatternValues().contains("/admin/usuarios")
                            && entry.getKey().getMethodsCondition()
                                    .getMethods()
                                    .contains(RequestMethod.GET)
            ));
        } finally {
            context.close();
        }
    }

    @Test
    void servletDejaLasRutasAdminAnidadasAlMapeoCompletoDeSpring() {
        var mappings = java.util.Arrays.asList(
                new SpringWebInitializer().getServletMappings()
        );

        assertTrue(mappings.contains("/"));
        assertTrue(mappings.contains("/spring/*"));
        assertFalse(mappings.contains("/admin/*"));
    }
}
