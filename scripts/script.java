class Script {
    public static void main(String[] args) {
        String lang = "Java";

        System.out.print("Content-Type: text/html\n\n");
        System.out.printf("<html><head><title>%s</title></head><body><h1>Hello world!</h1><p>I am a %s Program B)</p></body></html>", lang, lang);
    }
}
