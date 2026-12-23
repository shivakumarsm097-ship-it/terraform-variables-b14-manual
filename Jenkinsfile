pipeline {
    agent any

    options {
        disableConcurrentBuilds()
    }

    parameters {
        choice(name: 'ENV_NAME', choices: ['dev', 'qa'], description: 'Terraform workspace')
        choice(name: 'METHOD', choices: ['TF_VAR', 'VAR', 'VAR_FILE'], description: 'How to pass the value')
        string(name: 'CONTENT', defaultValue: 'hello from jenkins', description: 'Used by TF_VAR and VAR')
        choice(name: 'ACTION', choices: ['apply', 'destroy'], description: 'What to do')
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_CLI_ARGS_init = '-no-color'
        TF_CLI_ARGS_plan = '-no-color'
        TF_CLI_ARGS_apply = '-no-color'
        TF_CLI_ARGS_output = '-no-color'
    }

    stages {
        stage('Init') {
            steps {
                sh 'terraform init -input=false'
            }
        }
        stage('Workspace') {
            steps {
                sh 'terraform workspace select -or-create "$ENV_NAME"'
                sh 'terraform workspace list'
            }
        }
        stage('Plan with TF_VAR') {
            when { expression { params.METHOD == 'TF_VAR' } }
            environment {
                TF_VAR_content = "${params.CONTENT}"
            }
            steps {
                sh 'env | grep TF_VAR_'
                sh 'terraform plan -input=false $([ "$ACTION" = destroy ] && echo -destroy) -out=tfplan'
            }
        }
        stage('Plan with -var') {
            when { expression { params.METHOD == 'VAR' } }
            steps {
                sh 'terraform plan -input=false $([ "$ACTION" = destroy ] && echo -destroy) -var "content=$CONTENT" -out=tfplan'
            }
        }
        stage('Plan with -var-file') {
            when { expression { params.METHOD == 'VAR_FILE' } }
            steps {
                sh 'cat "envs/$ENV_NAME.tfvars"'
                sh 'terraform plan -input=false $([ "$ACTION" = destroy ] && echo -destroy) -var-file="envs/$ENV_NAME.tfvars" -out=tfplan'
            }
        }
        stage('Approve') {
            steps {
                input message: "Run ${params.ACTION} on ${params.ENV_NAME}?", ok: 'Yes'
            }
        }
        stage('Apply') {
            steps {
                sh 'terraform apply -input=false tfplan'
            }
        }
        stage('Output') {
            steps {
                sh 'terraform output'
                sh 'ls; cat cm-*.yaml || true'
            }
        }
    }

    post {
        cleanup {
            sh 'rm -f tfplan'
        }
    }
}
