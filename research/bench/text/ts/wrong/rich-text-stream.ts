// rich-text-stream's README, as written: its last line asks for `.italics()`.
import rich from "@rbxts/rich-text-stream";

export = rich().add("Hello, ").bold().fontColor("#ff0000").fontSize(20).add("world!").italics();
