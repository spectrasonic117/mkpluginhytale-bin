package com.${AUTHOR}.${PROJECT_NAME};

import com.hypixel.hytale.server.core.plugin.JavaPlugin;
import com.hypixel.hytale.server.core.plugin.JavaPluginInit;
import com.${AUTHOR}.${PROJECT_NAME}.managers.CommandManager;
import com.${AUTHOR}.${PROJECT_NAME}.managers.ConfigManager;
import com.${AUTHOR}.${PROJECT_NAME}.managers.EventManager;

import com.hypixel.hytale.logger.HytaleLogger;

import javax.annotation.Nonnull;

public class Main extends JavaPlugin {

    private static final HytaleLogger LOGGER = HytaleLogger.forEnclosingClass();

    public Main(@Nonnull JavaPluginInit init) {
        super(init);
        LOGGER.atInfo().log("Hola desde " + this.getName() + " version " + this.getManifest().getVersion().toString());
    }

    @Override
    public void setup() {
        super.setup();
        RegisterManagers();
        LOGGER.atInfo().log("${PROJECT_NAME} setup correctly!");
        LOGGER.atInfo().log("Developed by Spectrasonic.");
    }
    
    public void RegisterManagers() {
        CommandManager commandManager = new CommandManager(this);
        ConfigManager configManager = new ConfigManager(this);
        EventManager eventManager = new EventManager(this);

        commandManager.registerCommands();
        configManager.registerConfigs();
        eventManager.registerEvents();
    }
}