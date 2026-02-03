//CLMADJCL JOB (ACCT),'CLAIMS ADJUDICATION',
//         CLASS=A,MSGCLASS=X,MSGLEVEL=(1,1),
//         NOTIFY=&SYSUID,REGION=0M
//*********************************************************************
//*  JOB:       CLMADJCL                                              *
//*  PURPOSE:   CLAIMS ADJUDICATION BATCH PROCESS                     *
//*  AUTHOR:    TRAINING SAMPLE                                       *
//*  DATE:      2025-02-03                                            *
//*                                                                   *
//*  DESCRIPTION:                                                     *
//*  This JCL executes the Claims Adjudication batch process using    *
//*  CA-IDEAL and CA-Datacom. It processes input claim records        *
//*  through validation steps and produces adjudicated output.        *
//*                                                                   *
//*  STEPS:                                                           *
//*    STEP010 - Delete prior output files                            *
//*    STEP020 - Execute IDEAL batch run (CLMADJ00)                   *
//*    STEP030 - Print processing report                              *
//*                                                                   *
//*  FILES:                                                           *
//*    CLMINPUT - Input claims file (FB 200)                          *
//*    CLMOUTPT - Output adjudicated claims (FB 250)                  *
//*    CLMRPT   - Processing report (FB 132)                          *
//*                                                                   *
//*  DATASTORES (DATACOM):                                            *
//*    CLM-CLAIMS  - Existing claims history                          *
//*    CLM-PATIENT - Patient master data                              *
//*    CLM-PATINS  - Patient insurance records                        *
//*    CLM-ALLOWCD - Allowed diagnosis codes                          *
//*    CLM-PROCFEE - Procedure fee schedule                           *
//*    CLM-AUTH    - Prior authorization records                      *
//*                                                                   *
//*  MODIFICATION LOG:                                                *
//*  DATE       AUTHOR      DESCRIPTION                               *
//*  ---------- ----------  ----------------------------------------- *
//*  2025-02-03 TRAINING    INITIAL CREATION                          *
//*********************************************************************
//*
//*-------------------------------------------------------------------*
//*  SYMBOLIC PARAMETERS                                              *
//*-------------------------------------------------------------------*
// SET HLQ=PROD.CLAIMS
// SET IDEAL=CA.IDEAL.LOADLIB
// SET DATACOM=CA.DATACOM.LOADLIB
// SET DBID=CLMDB
//*
//*********************************************************************
//*  STEP010 - DELETE PRIOR OUTPUT FILES                              *
//*********************************************************************
//STEP010  EXEC PGM=IEFBR14
//CLMOUTPT DD  DSN=&HLQ..OUTPUT.CLAIMS,
//             DISP=(MOD,DELETE,DELETE),
//             SPACE=(TRK,0)
//CLMRPT   DD  DSN=&HLQ..REPORT.CLAIMS,
//             DISP=(MOD,DELETE,DELETE),
//             SPACE=(TRK,0)
//*
//*********************************************************************
//*  STEP020 - EXECUTE IDEAL BATCH RUN                                *
//*********************************************************************
//STEP020  EXEC PGM=IDLP3RUN,
//         PARM='CLMADJ00'
//*-------------------------------------------------------------------*
//*  IDEAL/DATACOM LIBRARIES                                          *
//*-------------------------------------------------------------------*
//STEPLIB  DD  DSN=&IDEAL,DISP=SHR
//         DD  DSN=&DATACOM,DISP=SHR
//*-------------------------------------------------------------------*
//*  IDEAL SYSTEM FILES                                               *
//*-------------------------------------------------------------------*
//IDLPRINT DD  SYSOUT=*
//IDLERROR DD  SYSOUT=*
//IDLLOG   DD  SYSOUT=*
//SYSOUT   DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  DUMMY
//*-------------------------------------------------------------------*
//*  DATACOM DATABASE CONNECTION                                      *
//*-------------------------------------------------------------------*
//DBSIDPR  DD  *
DBID=&DBID
/*
//*-------------------------------------------------------------------*
//*  DATACOM DATASTORE DEFINITIONS                                    *
//*-------------------------------------------------------------------*
//SYSIPT   DD  *
 $$DESSION BEGIN
 $$DESSION DATABASE=&DBID
/*
//*-------------------------------------------------------------------*
//*  INPUT CLAIMS FILE                                                *
//*-------------------------------------------------------------------*
//CLMINPUT DD  DSN=&HLQ..INPUT.CLAIMS,
//             DISP=SHR,
//             DCB=(RECFM=FB,LRECL=200,BLKSIZE=20000)
//*-------------------------------------------------------------------*
//*  OUTPUT ADJUDICATED CLAIMS FILE                                   *
//*-------------------------------------------------------------------*
//CLMOUTPT DD  DSN=&HLQ..OUTPUT.CLAIMS,
//             DISP=(NEW,CATLG,DELETE),
//             UNIT=SYSDA,
//             SPACE=(CYL,(10,5),RLSE),
//             DCB=(RECFM=FB,LRECL=250,BLKSIZE=25000)
//*-------------------------------------------------------------------*
//*  PROCESSING REPORT FILE                                           *
//*-------------------------------------------------------------------*
//CLMRPT   DD  DSN=&HLQ..REPORT.CLAIMS,
//             DISP=(NEW,CATLG,DELETE),
//             UNIT=SYSDA,
//             SPACE=(CYL,(2,1),RLSE),
//             DCB=(RECFM=FB,LRECL=132,BLKSIZE=13200)
//*
//*********************************************************************
//*  STEP030 - PRINT PROCESSING REPORT                                *
//*********************************************************************
//STEP030  EXEC PGM=IEBGENER,COND=(0,NE,STEP020)
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  DUMMY
//SYSUT1   DD  DSN=&HLQ..REPORT.CLAIMS,DISP=SHR
//SYSUT2   DD  SYSOUT=*,DCB=(RECFM=FBA,LRECL=133)
//*
//*********************************************************************
//*  END OF JOB                                                       *
//*********************************************************************
