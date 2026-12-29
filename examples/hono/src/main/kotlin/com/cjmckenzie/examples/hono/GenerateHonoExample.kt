package com.cjmckenzie.examples.hono

import aws.smithy.kotlin.codegen.KotlinCodegenPlugin
import com.cjmckenzie.zodhttpclient.ZodHttpClientSmithyPlugin
import com.cjmckenzie.zodhttpclient.hono.ZodHonoSmithyPlugin
import software.amazon.smithy.build.FileManifest
import software.amazon.smithy.build.PluginContext
import software.amazon.smithy.model.loader.ModelAssembler
import software.amazon.smithy.model.node.ArrayNode
import software.amazon.smithy.model.node.Node
import java.nio.file.Path
import kotlin.io.path.createDirectories

fun main(args: Array<String>) {
    require(args.size == 4) { "Usage: GenerateHonoExample <model> <honoOutputDir> <clientOutputDir> <kotlinOutputDir>" }

    val modelPath = Path.of(args[0])
    val honoOutputDir = Path.of(args[1])
    val clientOutputDir = Path.of(args[2])
    honoOutputDir.createDirectories()
    clientOutputDir.createDirectories()

    val model =
        ModelAssembler()
            .discoverModels()
            .addImport(modelPath)
            .assemble()
            .unwrap()

    val settings =
        Node.objectNode()
            .withMember("service", Node.from("com.example.hono#ExampleService"))

    val honoContext =
        PluginContext.builder()
            .model(model)
            .fileManifest(FileManifest.create(honoOutputDir))
            .settings(settings)
            .build()
    val clientSettings =
        settings
            .withMember("client", ArrayNode.fromStrings(listOf("fetch", "axios")))
    val clientContext =
        PluginContext.builder()
            .model(model)
            .fileManifest(FileManifest.create(clientOutputDir))
            .settings(clientSettings)
            .build()

    ZodHonoSmithyPlugin().execute(honoContext)
    val clientPlugin = ZodHttpClientSmithyPlugin()
    clientPlugin.execute(clientContext)
    clientPlugin.execute(
        PluginContext.builder()
            .model(model)
            .fileManifest(FileManifest.create(clientOutputDir.resolve("bodyless")))
            .settings(clientSettings.withMember("service", Node.from("com.example.hono#BodylessService")))
            .build(),
    )
    KotlinCodegenPlugin().execute(
        PluginContext.builder()
            .model(model)
            .fileManifest(FileManifest.create(Path.of(args[3])))
            .settings(
                settings.withMember(
                    "package",
                    Node.objectNode()
                        .withMember("name", "com.example.hono.client")
                        .withMember("version", "0.0.1"),
                ),
            )
            .build(),
    )
}
