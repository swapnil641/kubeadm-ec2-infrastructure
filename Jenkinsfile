
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['PLAN', 'APPLY', 'DESTROY'],
            description: 'Choose Terraform operation'
        )
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-southeast-2'

        TF_VAR_instance_type = 't3.small'

        TF_VAR_jenkins_vpc_id = 'vpc-0af8a25e9cd186c09'
        TF_VAR_jenkins_vpc_cidr = '172.31.0.0/16'
        TF_VAR_jenkins_route_table_id = 'rtb-02b2d494f70e566bf'
        TF_VAR_jenkins_security_group_id = 'sg-0b3faa0ddf7d5e769'

        K8S_INSTANCE_ID = 'i-0196254844c73f567'
        K8S_PRIVATE_IP = '10.20.1.108'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify AWS Identity') {
            steps {
                sh '''
                    echo "=================================="
                    echo "       AWS IDENTITY CHECK"
                    echo "=================================="

                    aws sts get-caller-identity \
                        --query '{Account:Account,Arn:Arn}' \
                        --output table

                    echo "AWS Region: $AWS_DEFAULT_REGION"
                    echo "EC2 Instance Type: $TF_VAR_instance_type"
                '''
            }
        }

        stage('Check Kubernetes Server Connection') {
            when {
                expression { params.ACTION == 'PLAN' }
            }
            steps {
                sh '''
                    echo "Checking connection to Kubernetes EC2..."

                    python3 - <<'PY'
import socket

host = "10.20.1.108"
port = 22

try:
    connection = socket.create_connection(
        (host, port),
        timeout=5
    )
    connection.close()
    print("SUCCESS: Jenkins can reach Kubernetes EC2 on port 22.")

except Exception as error:
    print("FAILED: Jenkins cannot reach Kubernetes EC2.")
    print(error)
    exit(1)
PY
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                sh '''
                    terraform init -input=false -reconfigure \
                        -backend-config="bucket=java-microservice-terraform-state-828874705664" \
                        -backend-config="key=kubeadm-ec2/dev/terraform.tfstate" \
                        -backend-config="region=ap-southeast-2" \
                        -backend-config="encrypt=true" \
                        -backend-config="use_lockfile=true"
                '''
            }
        }

        stage('Terraform Format') {
            steps {
                sh 'terraform fmt -check -recursive'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                script {
                    if (params.ACTION == 'DESTROY') {
                        sh '''
                            terraform plan \
                                -destroy \
                                -input=false \
                                -out=tfplan
                        '''
                    } else {
                        sh '''
                            terraform plan \
                                -input=false \
                                -out=tfplan
                        '''
                    }
                }
            }
        }

        stage('Review Terraform Plan') {
            steps {
                sh 'terraform show -no-color tfplan'
            }
        }

        stage('Terraform Apply') {
            when {
                expression {
                    params.ACTION == 'APPLY' ||
                    params.ACTION == 'DESTROY'
                }
            }
            steps {
                sh 'terraform apply -input=false tfplan'
            }
        }

        stage('Test EC2 Instance Connect') {
            when {
                expression { params.ACTION == 'APPLY' }
            }
            steps {
                sh '''
                    set -e

                    KEY_DIR="$(mktemp -d)"
                    KEY_FILE="$KEY_DIR/id_ed25519"

                    trap 'rm -rf "$KEY_DIR"' EXIT

                    echo "Generating temporary SSH key..."

                    ssh-keygen -q -t ed25519 -N "" -f "$KEY_FILE"

                    echo "Getting EC2 availability zone..."

                    AZ=$(aws ec2 describe-instances \
                        --instance-ids "$K8S_INSTANCE_ID" \
                        --query 'Reservations[0].Instances[0].Placement.AvailabilityZone' \
                        --output text)

                    echo "Sending temporary SSH key..."

                    aws ec2-instance-connect send-ssh-public-key \
                        --instance-id "$K8S_INSTANCE_ID" \
                        --availability-zone "$AZ" \
                        --instance-os-user ubuntu \
                        --ssh-public-key "file://$KEY_FILE.pub"

                    echo "Testing SSH authentication..."

                    ssh -i "$KEY_FILE" \
                        -o IdentitiesOnly=yes \
                        -o StrictHostKeyChecking=accept-new \
                        -o ConnectTimeout=10 \
                        ubuntu@"$K8S_PRIVATE_IP" \
                        'echo "SUCCESS: SSH login works!"; hostname; whoami'
                '''
            }
        }
    }

    post {
        always {
            archiveArtifacts(
                artifacts: 'tfplan',
                allowEmptyArchive: true
            )
        }
    }
}
