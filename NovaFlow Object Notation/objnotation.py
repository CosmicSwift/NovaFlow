nextflow.enable.dsl = 2

def parseNfon(File nfonFile) {
    def config = [:]
    nfonFile.eachLine { rawLine ->
        def line = rawLine.split('#')[0].trim()
        if (line && line.contains('=')) {
            def parts = line.split('=', 2)
            def key = parts[0].split('::')[0].trim()
            def val = parts[1].trim()
            
            if (val == 'true' || val == 'false') {
                config[key] = val.toBoolean()
            } else if (val.startsWith('"') && val.endsWith('"')) {
                config[key] = val[1..-2]
            } else if (val.isInteger()) {
                config[key] = val.toInteger()
            } else {
                config[key] = val
            }
        }
    }
    return config
}

process RUN_NOVAFLOW_TASK {
    input:
    val cfg

    output:
    stdout

    script:
    """
    echo "Running engine: ${cfg.engine} with ${cfg.threads} threads"
    """
}

workflow {
    def nfonFile = file("${projectDir}/config.nfon")
    def configMap = parseNfon(nfonFile)
    
    Channel.of(configMap) | RUN_NOVAFLOW_TASK | view()
}
