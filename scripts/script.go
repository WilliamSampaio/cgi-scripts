package main

import "fmt"

func main() {
	lang := "Go"

	fmt.Print("Content-Type: text/html\n\n")
	fmt.Printf("<html><head><title>%s</title></head><body><h1>Hello world!</h1><p>I am a %s Program :D</p></body></html>", lang, lang)
}
