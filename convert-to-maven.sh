#!/bin/bash

echo "� GRADLE TO MAVEN CONVERSION"
echo "============================="

# Step 1: Create Maven directory structure  
echo "📁 Creating Maven directory structure..."
mkdir -p src/main/java
mkdir -p src/main/resources
mkdir -p src/test/java
mkdir -p src/test/resources

# Step 2: Move API source code
echo "📦 Moving API source code..."
if [ -d "api/src/main/java" ]; then
    cp -r api/src/main/java/* src/main/java/ 2>/dev/null || true
fi
if [ -d "api/src/main/resources" ]; then
    cp -r api/src/main/resources/* src/main/resources/ 2>/dev/null || true
fi
if [ -d "api/src/test/java" ]; then
    cp -r api/src/test/java/* src/test/java/ 2>/dev/null || true
fi
if [ -d "api/src/test/resources" ]; then
    cp -r api/src/test/resources/* src/test/resources/ 2>/dev/null || true
fi

# Step 3: Generate minimal POM based on Gradle analysis
echo "📝 Generating pom.xml..."
cat > pom.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>io.github.marquezproject</groupId>
    <artifactId>marquez-api</artifactId>
    <version>0.53.0</version>
    <packaging>jar</packaging>
    
    <name>Marquez API</name>
    <description>Collect, aggregate, and visualize a data ecosystem's metadata</description>

    <properties>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        
        <!-- Key versions from Gradle build -->
        <dropwizard.version>4.0.16</dropwizard.version>
        <lombok.version>1.18.34</lombok.version>
        <junit5.version>5.11.4</junit5.version>
        <postgresql.version>42.7.7</postgresql.version>
        <jakarta.version>9.1.0</jakarta.version>
        <jdbi3.version>3.45.4</jdbi3.version>
    </properties>

    <dependencies>
        <!-- Core Dropwizard -->
        <dependency>
            <groupId>io.dropwizard</groupId>
            <artifactId>dropwizard-core</artifactId>
            <version>${dropwizard.version}</version>
        </dependency>
        <dependency>
            <groupId>io.dropwizard</groupId>
            <artifactId>dropwizard-jdbi3</artifactId>
            <version>${dropwizard.version}</version>
        </dependency>
        
        <!-- Database -->
        <dependency>
            <groupId>org.postgresql</groupId>
            <artifactId>postgresql</artifactId>
            <version>${postgresql.version}</version>
        </dependency>
        
        <!-- Lombok -->
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <version>${lombok.version}</version>
            <scope>provided</scope>
        </dependency>
        
        <!-- Test Dependencies -->
        <dependency>
            <groupId>org.junit.jupiter</groupId>
            <artifactId>junit-jupiter</artifactId>
            <version>${junit5.version}</version>
            <scope>test</scope>
        </dependency>
    </dependencies>

    <build>
        <plugins>
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-compiler-plugin</artifactId>
                <version>3.11.0</version>
                <configuration>
                    <source>17</source>
                    <target>17</target>
                    <annotationProcessorPaths>
                        <path>
                            <groupId>org.projectlombok</groupId>
                            <artifactId>lombok</artifactId>
                            <version>${lombok.version}</version>
                        </path>
                    </annotationProcessorPaths>
                </configuration>
            </plugin>
            
            <plugin>
                <groupId>org.apache.maven.plugins</groupId>
                <artifactId>maven-shade-plugin</artifactId>
                <version>3.4.1</version>
                <configuration>
                    <transformers>
                        <transformer implementation="org.apache.maven.plugins.shade.resource.ManifestResourceTransformer">
                            <mainClass>marquez.MarquezApp</mainClass>
                        </transformer>
                        <transformer implementation="org.apache.maven.plugins.shade.resource.ServicesResourceTransformer"/>
                    </transformers>
                    <createDependencyReducedPom>false</createDependencyReducedPom>
                </configuration>
                <executions>
                    <execution>
                        <phase>package</phase>
                        <goals>
                            <goal>shade</goal>
                        </goals>
                    </execution>
                </executions>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# Step 4: Set up Maven wrapper
echo "🔧 Setting up Maven wrapper..."
if command -v mvn >/dev/null 2>&1; then
    mvn wrapper:wrapper -Dmaven=3.9.4
fi

echo "✅ Basic conversion complete!"
echo ""
echo "Next steps:"
echo "1. Configure Maven proxy in ~/.m2/settings.xml if needed"
echo "2. Test: ./mvnw clean compile"
echo "3. Build: ./mvnw clean package"
EOF

chmod +x convert-to-maven.sh